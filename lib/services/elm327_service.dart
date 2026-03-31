import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/obd_reading.dart';

/// OBD2 PID definitions
class ObdPid {
  final String mode;
  final String pid;
  final String name;
  final String unit;
  final double Function(List<int> bytes) decode;

  const ObdPid(this.mode, this.pid, this.name, this.unit, this.decode);
}

/// ELM327 Bluetooth OBD2 communication service
class Elm327Service {
  BluetoothConnection? _connection;
  BluetoothDevice? _device;
  bool _isConnected = false;
  String _buffer = '';

  final StreamController<ObdReading> _readingController =
      StreamController<ObdReading>.broadcast();
  final StreamController<String> _rawResponseController =
      StreamController<String>.broadcast();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  Stream<ObdReading> get readingStream => _readingController.stream;
  Stream<String> get rawResponseStream => _rawResponseController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _isConnected;
  BluetoothDevice? get connectedDevice => _device;

  /// Standard OBD2 PIDs
  static final List<ObdPid> standardPids = [
    ObdPid('01', '0C', 'RPM', 'rpm', (b) => ((b[0] * 256) + b[1]) / 4.0),
    ObdPid('01', '0D', 'Speed', 'km/h', (b) => b[0].toDouble()),
    ObdPid('01', '05', 'Coolant Temp', '°C', (b) => b[0] - 40.0),
    ObdPid('01', '0F', 'Intake Temp', '°C', (b) => b[0] - 40.0),
    ObdPid('01', '04', 'Engine Load', '%', (b) => b[0] * 100.0 / 255.0),
    ObdPid('01', '11', 'Throttle Position', '%', (b) => b[0] * 100.0 / 255.0),
    ObdPid('01', '10', 'MAF Flow', 'g/s', (b) => ((b[0] * 256) + b[1]) / 100.0),
    ObdPid('01', '0A', 'Fuel Pressure', 'kPa', (b) => b[0] * 3.0),
    ObdPid('01', '2F', 'Fuel Level', '%', (b) => b[0] * 100.0 / 255.0),
    ObdPid('01', '42', 'Battery Voltage', 'V', (b) => ((b[0] * 256) + b[1]) / 1000.0),
    ObdPid('01', '0E', 'Timing Advance', '°', (b) => (b[0] / 2.0) - 64.0),
    ObdPid('01', '5E', 'Fuel Rate', 'L/h', (b) => ((b[0] * 256) + b[1]) / 20.0),
  ];

  /// Scan for Bluetooth devices
  Future<List<BluetoothDevice>> scanDevices() async {
    return await FlutterBluetoothSerial.instance.getBondedDevices();
  }

  /// Connect to an ELM327 device
  Future<bool> connect(BluetoothDevice device) async {
    try {
      _device = device;
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      _connectionController.add(true);

      // Listen for incoming data
      _connection!.input?.listen(
        (data) => _onDataReceived(data),
        onDone: () => _onDisconnected(),
        onError: (_) => _onDisconnected(),
      );

      // Initialize ELM327
      await _initElm327();
      return true;
    } catch (e) {
      _isConnected = false;
      _connectionController.add(false);
      return false;
    }
  }

  /// Initialize the ELM327 adapter
  Future<void> _initElm327() async {
    await _sendCommand('ATZ');     // Reset
    await Future.delayed(Duration(seconds: 1));
    await _sendCommand('ATE0');    // Echo off
    await _sendCommand('ATL0');    // Linefeeds off
    await _sendCommand('ATS0');    // Spaces off
    await _sendCommand('ATH0');    // Headers off
    await _sendCommand('ATSP0');   // Auto-detect protocol
  }

  /// Send a raw AT/OBD command
  Future<String> _sendCommand(String command) async {
    if (_connection == null || !_isConnected) {
      throw Exception('Not connected to ELM327');
    }

    _buffer = '';
    _connection!.output.add(Uint8List.fromList(utf8.encode('$command\r')));
    await _connection!.output.allSent;

    // Wait for response (prompt character '>')
    final completer = Completer<String>();
    Timer? timeout;

    void checkBuffer() {
      if (_buffer.contains('>')) {
        timeout?.cancel();
        final response = _buffer.replaceAll('>', '').trim();
        _rawResponseController.add('$command -> $response');
        completer.complete(response);
      }
    }

    final sub = rawResponseStream.listen((_) {});
    timeout = Timer(Duration(seconds: 5), () {
      sub.cancel();
      if (!completer.isCompleted) {
        completer.complete(_buffer.replaceAll('>', '').trim());
      }
    });

    // Poll for prompt
    Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (completer.isCompleted) {
        timer.cancel();
        sub.cancel();
        return;
      }
      checkBuffer();
    });

    return completer.future;
  }

  void _onDataReceived(Uint8List data) {
    _buffer += utf8.decode(data, allowMalformed: true);
  }

  void _onDisconnected() {
    _isConnected = false;
    _connection = null;
    _connectionController.add(false);
  }

  /// Read a single OBD PID value
  Future<double?> readPid(ObdPid pid) async {
    try {
      final response = await _sendCommand('${pid.mode}${pid.pid}');

      // Parse hex response: "410CXXXX" -> extract data bytes after mode+pid echo
      final clean = response.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');
      if (clean.length < 6 || clean.contains('NODATA') || clean.contains('ERROR')) {
        return null;
      }

      // Skip the first 4 chars (mode response + PID), parse remaining as data bytes
      final dataHex = clean.substring(4);
      final bytes = <int>[];
      for (int i = 0; i < dataHex.length; i += 2) {
        if (i + 2 <= dataHex.length) {
          bytes.add(int.parse(dataHex.substring(i, i + 2), radix: 16));
        }
      }

      if (bytes.isEmpty) return null;
      return pid.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Read all standard PIDs and return an ObdReading
  Future<ObdReading> readAllPids({double? latitude, double? longitude, double? altitude}) async {
    double? rpm, engineLoad, coolantTemp, intakeTemp, throttlePos;
    double? speedKmh, mafFlow, fuelPressure, fuelLevel, fuelRate;
    double? batteryVoltage, timingAdvance;

    for (final pid in standardPids) {
      final value = await readPid(pid);
      if (value == null) continue;

      switch (pid.pid) {
        case '0C': rpm = value; break;
        case '0D': speedKmh = value; break;
        case '05': coolantTemp = value; break;
        case '0F': intakeTemp = value; break;
        case '04': engineLoad = value; break;
        case '11': throttlePos = value; break;
        case '10': mafFlow = value; break;
        case '0A': fuelPressure = value; break;
        case '2F': fuelLevel = value; break;
        case '42': batteryVoltage = value; break;
        case '0E': timingAdvance = value; break;
        case '5E': fuelRate = value; break;
      }
    }

    final reading = ObdReading(
      recordedAt: DateTime.now(),
      rpm: rpm,
      engineLoad: engineLoad,
      coolantTemp: coolantTemp,
      intakeTemp: intakeTemp,
      throttlePos: throttlePos,
      speedKmh: speedKmh,
      mafFlow: mafFlow,
      fuelPressure: fuelPressure,
      fuelLevel: fuelLevel,
      fuelRate: fuelRate,
      batteryVoltage: batteryVoltage,
      timingAdvance: timingAdvance,
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
    );

    _readingController.add(reading);
    return reading;
  }

  /// Read DTCs (mode 03)
  Future<List<String>> readDtcs() async {
    final response = await _sendCommand('03');
    final clean = response.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');

    if (clean.length < 6 || clean.contains('NODATA')) return [];

    final dtcData = clean.substring(2); // skip "43" response header
    final codes = <String>[];

    for (int i = 0; i < dtcData.length; i += 4) {
      if (i + 4 > dtcData.length) break;
      final dtcHex = dtcData.substring(i, i + 4);
      if (dtcHex == '0000') continue;

      final firstChar = int.parse(dtcHex[0], radix: 16);
      final prefix = ['P', 'C', 'B', 'U'][firstChar >> 2];
      final digit2 = (firstChar & 0x03).toString();
      final rest = dtcHex.substring(1);
      codes.add('$prefix$digit2$rest');
    }

    return codes;
  }

  /// Clear DTCs (mode 04)
  Future<bool> clearDtcs() async {
    final response = await _sendCommand('04');
    return response.contains('44') || !response.contains('ERROR');
  }

  /// Get the ELM327 device info
  Future<String> getDeviceInfo() async {
    return await _sendCommand('ATI');
  }

  /// Get the detected OBD protocol
  Future<String> getProtocol() async {
    return await _sendCommand('ATDP');
  }

  /// Disconnect from the ELM327
  Future<void> disconnect() async {
    try {
      _connection?.dispose();
    } catch (_) {}
    _connection = null;
    _isConnected = false;
    _device = null;
    _connectionController.add(false);
  }

  void dispose() {
    disconnect();
    _readingController.close();
    _rawResponseController.close();
    _connectionController.close();
  }
}
