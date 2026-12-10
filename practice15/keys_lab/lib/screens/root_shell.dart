import 'package:material_ui/material_ui.dart';

import 'dashboard_screen.dart';
import 'global_screen.dart';
import 'lists_screen.dart';
import 'reparent_screen.dart';
import 'storage_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _selectedIndex = 0;
  final List<Widget?> _screens = List<Widget?>.filled(5, null);

  static const _destinations = <NavigationDestination>[
    NavigationDestination(icon: Icon(Icons.list_alt), label: 'Списки'),
    NavigationDestination(icon: Icon(Icons.my_location), label: 'GlobalKey'),
    NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Перенос'),
    NavigationDestination(icon: Icon(Icons.save), label: 'Хранилище'),
    NavigationDestination(icon: Icon(Icons.dashboard), label: 'Дашборд'),
  ];

  @override
  void initState() {
    super.initState();
    _screens[0] = const ListsScreen();
  }

  Widget _createScreen(int index) {
    return switch (index) {
      0 => const ListsScreen(),
      1 => const GlobalScreen(),
      2 => const ReparentScreen(),
      3 => const StorageScreen(),
      4 => const DashboardScreen(),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          for (var index = 0; index < _screens.length; index++)
            _screens[index] ?? const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _destinations,
        onDestinationSelected: (index) {
          setState(() {
            _screens[index] ??= _createScreen(index);
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
