import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/vehicle.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      body: state.vehicles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.no_crash, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No vehicles yet'),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () => _showAddVehicle(context, state),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Vehicle'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: state.loadVehicles,
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: state.vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = state.vehicles[index];
                  final isSelected = state.selectedVehicle?.id == vehicle.id;

                  return Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: ListTile(
                      leading: const Icon(Icons.directions_car, size: 40),
                      title: Text(vehicle.displayTitle),
                      subtitle: Text([
                        if (vehicle.vin != null) 'VIN: ${vehicle.vin}',
                        if (vehicle.odometerKm != null)
                          '${vehicle.odometerKm!.toStringAsFixed(0)} km',
                      ].join(' | ')),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      onTap: () => state.selectVehicle(vehicle),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddVehicle(context, state),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddVehicle(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController();
    final vinCtrl = TextEditingController();
    final makeCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final yearCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Vehicle',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  hintText: 'e.g. My Honda Civic',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vinCtrl,
                decoration: const InputDecoration(
                  labelText: 'VIN',
                  border: OutlineInputBorder(),
                ),
                maxLength: 17,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: makeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Make',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: modelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Model',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yearCtrl,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (nameCtrl.text.isEmpty) return;
                  await state.addVehicle(Vehicle(
                    name: nameCtrl.text,
                    vin: vinCtrl.text.isNotEmpty ? vinCtrl.text : null,
                    make: makeCtrl.text.isNotEmpty ? makeCtrl.text : null,
                    model: modelCtrl.text.isNotEmpty ? modelCtrl.text : null,
                    year: int.tryParse(yearCtrl.text),
                  ));
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Add Vehicle'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
