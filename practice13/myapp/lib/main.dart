import 'package:material_ui/material_ui.dart';

import 'screens/bank_screen.dart';
import 'screens/context_screen.dart';
import 'screens/keys_screen.dart';
import 'screens/scaffold_screen.dart';
import 'screens/widgets_screen.dart';

void main() {
  runApp(const WidgetPracticeApp());
}

class WidgetPracticeApp extends StatelessWidget {
  const WidgetPracticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Практика Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4257B2)),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4257B2),
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      themeMode: ThemeMode.system,
      routes: {
        '/': (context) => const PracticeShell(),
        '/route-details': (context) => const RouteDetailsScreen(),
      },
      initialRoute: '/',
    );
  }
}

class PracticeShell extends StatefulWidget {
  const PracticeShell({super.key});

  @override
  State<PracticeShell> createState() => _PracticeShellState();
}

class _PracticeShellState extends State<PracticeShell> {
  int _selectedIndex = 0;

  static const _screens = [
    BankScreen(),
    WidgetsScreen(),
    ContextScreen(),
    KeysScreen(),
    ScaffoldExamplesScreen(),
  ];

  static const _items = [
    NavigationDestination(
      icon: Icon(Icons.account_balance_wallet),
      label: 'Банк',
    ),
    NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Виджеты'),
    NavigationDestination(
      icon: Icon(Icons.account_tree_outlined),
      label: 'Контекст',
    ),
    NavigationDestination(icon: Icon(Icons.key_outlined), label: 'Ключи'),
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      label: 'Каркас',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        destinations: _items,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
      ),
    );
  }
}

class RouteDetailsScreen extends StatelessWidget {
  const RouteDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('Аргументы маршрута')),
      body: Center(child: Text(arguments?.toString() ?? 'Нет параметров')),
    );
  }
}
