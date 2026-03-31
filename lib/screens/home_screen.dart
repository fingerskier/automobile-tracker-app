import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'vehicle_list_screen.dart';
import 'bluetooth_screen.dart';
import 'dashboard_screen.dart';
import 'dtc_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _screens = const [
    VehicleListScreen(),
    BluetoothScreen(),
    DashboardScreen(),
    DtcScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Tracker'),
        actions: [
          if (state.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  if (state.user!.avatarUrl != null)
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(state.user!.avatarUrl!),
                    ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'signout') state.signOut();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'signout',
                        child: Text('Sign out (${state.user!.email})'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.garage_outlined),
            selectedIcon: Icon(Icons.garage),
            label: 'Vehicles',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.bluetooth,
              color: state.elm327.isConnected ? Colors.blue : null,
            ),
            selectedIcon: const Icon(Icons.bluetooth_connected),
            label: 'Connect',
          ),
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.dtcCodes.isNotEmpty,
              label: Text('${state.dtcCodes.length}'),
              child: const Icon(Icons.warning_outlined),
            ),
            selectedIcon: const Icon(Icons.warning),
            label: 'DTCs',
          ),
        ],
      ),
    );
  }
}
