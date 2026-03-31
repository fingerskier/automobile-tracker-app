import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../models/obd_reading.dart';
import '../models/dtc.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/elm327_service.dart';

class AppState extends ChangeNotifier {
  AppUser? _user;
  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;
  bool _isLoading = false;
  String? _error;

  // OBD
  final Elm327Service elm327 = Elm327Service();
  ObdReading? _latestReading;
  List<ObdReading> _readingHistory = [];
  List<Dtc> _dtcCodes = [];
  bool _isPolling = false;

  AppUser? get user => _user;
  List<Vehicle> get vehicles => _vehicles;
  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ObdReading? get latestReading => _latestReading;
  List<ObdReading> get readingHistory => _readingHistory;
  List<Dtc> get dtcCodes => _dtcCodes;
  bool get isPolling => _isPolling;

  // Auth
  Future<bool> signIn() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await AuthService.signIn();
      if (_user != null) await loadVehicles();
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> trySilentSignIn() async {
    try {
      _user = await AuthService.silentSignIn();
      if (_user != null) await loadVehicles();
      notifyListeners();
      return _user != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> signOut() async {
    await AuthService.signOut();
    _user = null;
    _vehicles = [];
    _selectedVehicle = null;
    await elm327.disconnect();
    notifyListeners();
  }

  // Vehicles
  Future<void> loadVehicles() async {
    try {
      final response = await ApiService.get('/vehicles');
      final list = response['data'] as List? ?? [];
      _vehicles = list.map((v) => Vehicle.fromJson(v)).toList();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load vehicles: $e';
      notifyListeners();
    }
  }

  Future<Vehicle?> addVehicle(Vehicle vehicle) async {
    try {
      final response = await ApiService.post('/vehicles', vehicle.toJson());
      final created = Vehicle.fromJson(response);
      _vehicles.insert(0, created);
      notifyListeners();
      return created;
    } catch (e) {
      _error = 'Failed to add vehicle: $e';
      notifyListeners();
      return null;
    }
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    _readingHistory = [];
    _dtcCodes = [];
    notifyListeners();
    loadReadingHistory();
    loadDtcs();
  }

  // OBD Readings
  Future<void> pollOnce({double? lat, double? lng, double? alt}) async {
    if (!elm327.isConnected || _selectedVehicle == null) return;

    try {
      _latestReading = await elm327.readAllPids(
        latitude: lat,
        longitude: lng,
        altitude: alt,
      );
      notifyListeners();

      // Upload to server
      await ApiService.post(
        '/vehicles/${_selectedVehicle!.id}/readings',
        _latestReading!.toJson(),
      );
    } catch (e) {
      _error = 'OBD read error: $e';
      notifyListeners();
    }
  }

  Future<void> startPolling({Duration interval = const Duration(seconds: 2)}) async {
    _isPolling = true;
    notifyListeners();

    while (_isPolling && elm327.isConnected) {
      await pollOnce();
      await Future.delayed(interval);
    }
  }

  void stopPolling() {
    _isPolling = false;
    notifyListeners();
  }

  Future<void> loadReadingHistory() async {
    if (_selectedVehicle == null) return;
    try {
      final response = await ApiService.get(
        '/vehicles/${_selectedVehicle!.id}/readings',
        query: {'limit': '50'},
      );
      final list = response['data'] as List? ?? [];
      _readingHistory = list.map((r) => ObdReading.fromJson(r)).toList();
      notifyListeners();
    } catch (_) {}
  }

  // DTCs
  Future<void> loadDtcs() async {
    if (_selectedVehicle == null) return;
    try {
      final response = await ApiService.get(
        '/vehicles/${_selectedVehicle!.id}/dtcs',
        query: {'active': 'true'},
      );
      final list = response['data'] as List? ?? [];
      _dtcCodes = list.map((d) => Dtc.fromJson(d)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> scanDtcs() async {
    if (!elm327.isConnected || _selectedVehicle == null) return;

    try {
      final codes = await elm327.readDtcs();
      if (codes.isNotEmpty) {
        final dtcList = codes.map((code) => {
          'code': code,
          'severity': 'confirmed',
          'detectedAt': DateTime.now().toIso8601String(),
        }).toList();

        await ApiService.post(
          '/vehicles/${_selectedVehicle!.id}/dtcs',
          dtcList,
        );
        await loadDtcs();
      }
    } catch (e) {
      _error = 'DTC scan error: $e';
      notifyListeners();
    }
  }

  Future<void> clearAllDtcs() async {
    if (_selectedVehicle == null) return;

    try {
      // Clear on vehicle
      if (elm327.isConnected) {
        await elm327.clearDtcs();
      }
      // Clear on server
      await ApiService.put(
        '/vehicles/${_selectedVehicle!.id}/dtcs/clear-all',
        {},
      );
      await loadDtcs();
    } catch (e) {
      _error = 'Clear DTCs error: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isPolling = false;
    elm327.dispose();
    super.dispose();
  }
}
