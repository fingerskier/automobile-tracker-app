import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  List<BluetoothDevice> _devices = [];
  bool _scanning = false;
  String? _connectingTo;
  String _deviceInfo = '';
  String _protocol = '';

  @override
  void initState() {
    super.initState();
    _scan();
  }

  Future<void> _scan() async {
    setState(() => _scanning = true);
    try {
      final state = context.read<AppState>();
      _devices = await state.elm327.scanDevices();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e')),
        );
      }
    }
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _connect(BluetoothDevice device) async {
    setState(() => _connectingTo = device.address);
    final state = context.read<AppState>();

    final success = await state.elm327.connect(device);
    if (success && mounted) {
      final info = await state.elm327.getDeviceInfo();
      final proto = await state.elm327.getProtocol();
      setState(() {
        _deviceInfo = info;
        _protocol = proto;
        _connectingTo = null;
      });
    } else if (mounted) {
      setState(() => _connectingTo = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to connect')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final connected = state.elm327.isConnected;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Connection status card
          Card(
            color: connected
                ? Colors.green.withAlpha(40)
                : Colors.red.withAlpha(40),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    connected
                        ? Icons.bluetooth_connected
                        : Icons.bluetooth_disabled,
                    size: 48,
                    color: connected ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    connected
                        ? 'Connected: ${state.elm327.connectedDevice?.name ?? "Unknown"}'
                        : 'Not Connected',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (_deviceInfo.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Device: $_deviceInfo',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (_protocol.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Protocol: $_protocol',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (connected) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await state.elm327.disconnect();
                        setState(() {
                          _deviceInfo = '';
                          _protocol = '';
                        });
                      },
                      icon: const Icon(Icons.bluetooth_disabled),
                      label: const Text('Disconnect'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Paired devices list
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Paired Devices',
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                onPressed: _scanning ? null : _scan,
                icon: _scanning
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _devices.isEmpty
                ? const Center(
                    child: Text(
                      'No paired Bluetooth devices found.\n'
                      'Pair your ELM327 in Android Bluetooth settings first.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      final isConnecting = _connectingTo == device.address;
                      final isThisConnected = connected &&
                          state.elm327.connectedDevice?.address == device.address;

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.bluetooth,
                            color: isThisConnected ? Colors.blue : null,
                          ),
                          title: Text(device.name ?? 'Unknown Device'),
                          subtitle: Text(device.address),
                          trailing: isConnecting
                              ? const SizedBox(
                                  width: 24, height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : isThisConnected
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : const Icon(Icons.chevron_right),
                          onTap: (isConnecting || isThisConnected)
                              ? null
                              : () => _connect(device),
                        ),
                      );
                    },
                  ),
          ),

          // Tip
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Tip: ELM327 devices typically appear as "OBDII" or "OBD" in the list.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
