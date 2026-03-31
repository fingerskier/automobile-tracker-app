import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/gauge_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reading = state.latestReading;
    final connected = state.elm327.isConnected;
    final vehicle = state.selectedVehicle;

    if (vehicle == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Select a vehicle first'),
          ],
        ),
      );
    }

    if (!connected) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bluetooth_disabled, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Connect to your ELM327 adapter'),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Vehicle + status bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  vehicle.displayTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (state.isPolling)
                FilledButton.tonalIcon(
                  onPressed: state.stopPolling,
                  icon: const Icon(Icons.stop, size: 18),
                  label: const Text('Stop'),
                )
              else
                FilledButton.icon(
                  onPressed: () => state.startPolling(),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Start'),
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: state.isPolling ? null : () => state.pollOnce(),
                icon: const Icon(Icons.refresh),
                tooltip: 'Read once',
              ),
            ],
          ),
        ),

        // Gauges grid
        Expanded(
          child: reading == null
              ? const Center(child: Text('Press Start or Refresh to read OBD data'))
              : GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(8),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.4,
                  children: [
                    GaugeCard(
                      label: 'RPM',
                      value: reading.rpm,
                      unit: 'rpm',
                      max: 8000,
                      icon: Icons.speed,
                      color: Colors.red,
                    ),
                    GaugeCard(
                      label: 'Speed',
                      value: reading.speedKmh,
                      unit: 'km/h',
                      max: 250,
                      icon: Icons.speed,
                      color: Colors.blue,
                    ),
                    GaugeCard(
                      label: 'Coolant',
                      value: reading.coolantTemp,
                      unit: '°C',
                      max: 130,
                      icon: Icons.thermostat,
                      color: reading.coolantTemp != null && reading.coolantTemp! > 100
                          ? Colors.red
                          : Colors.orange,
                    ),
                    GaugeCard(
                      label: 'Engine Load',
                      value: reading.engineLoad,
                      unit: '%',
                      max: 100,
                      icon: Icons.engineering,
                      color: Colors.green,
                    ),
                    GaugeCard(
                      label: 'Throttle',
                      value: reading.throttlePos,
                      unit: '%',
                      max: 100,
                      icon: Icons.control_camera,
                      color: Colors.purple,
                    ),
                    GaugeCard(
                      label: 'Battery',
                      value: reading.batteryVoltage,
                      unit: 'V',
                      max: 16,
                      icon: Icons.battery_charging_full,
                      color: Colors.teal,
                    ),
                    GaugeCard(
                      label: 'Fuel Level',
                      value: reading.fuelLevel,
                      unit: '%',
                      max: 100,
                      icon: Icons.local_gas_station,
                      color: reading.fuelLevel != null && reading.fuelLevel! < 15
                          ? Colors.red
                          : Colors.amber,
                    ),
                    GaugeCard(
                      label: 'Intake Temp',
                      value: reading.intakeTemp,
                      unit: '°C',
                      max: 80,
                      icon: Icons.air,
                      color: Colors.cyan,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
