import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class DtcScreen extends StatelessWidget {
  const DtcScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final vehicle = state.selectedVehicle;
    final connected = state.elm327.isConnected;

    if (vehicle == null) {
      return const Center(child: Text('Select a vehicle first'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Action bar
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Diagnostic Trouble Codes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: connected ? () => state.scanDtcs() : null,
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Scan'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: state.dtcCodes.isNotEmpty
                    ? () => _confirmClear(context, state)
                    : null,
                icon: const Icon(Icons.delete_sweep, size: 18),
                label: const Text('Clear'),
              ),
            ],
          ),
        ),

        if (!connected)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Connect to ELM327 to scan for live DTCs. '
                        'Previously stored codes are shown below.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // DTC list
        Expanded(
          child: state.dtcCodes.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 64, color: Colors.green),
                      SizedBox(height: 16),
                      Text('No active trouble codes'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: state.dtcCodes.length,
                  itemBuilder: (context, index) {
                    final dtc = state.dtcCodes[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _severityColor(dtc.severity),
                          child: Text(
                            dtc.code.isNotEmpty ? dtc.code[0] : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          dtc.code,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${dtc.systemName} - ${dtc.severity}'),
                            if (dtc.description != null)
                              Text(dtc.description!),
                          ],
                        ),
                        isThreeLine: dtc.description != null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'permanent': return Colors.red;
      case 'confirmed': return Colors.orange;
      case 'pending': return Colors.yellow.shade700;
      default: return Colors.grey;
    }
  }

  void _confirmClear(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All DTCs?'),
        content: const Text(
          'This will clear all diagnostic trouble codes from the vehicle ECU '
          'and mark them as cleared on the server. The check engine light '
          'should turn off if no active faults remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.clearAllDtcs();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
