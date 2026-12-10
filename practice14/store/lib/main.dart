import 'package:material_ui/material_ui.dart';

import 'screens/basics_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/forms_screen.dart';
import 'screens/interactions_screen.dart';
import 'screens/layout_screen.dart';
import 'screens/lists_screen.dart';

void main() {
  runApp(const WidgetPracticeApp());
}

class WidgetPracticeApp extends StatelessWidget {
  const WidgetPracticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Практика виджетов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const ShowcaseShell(),
    );
  }
}

class ShowcaseShell extends StatefulWidget {
  const ShowcaseShell({super.key});

  @override
  State<ShowcaseShell> createState() => _ShowcaseShellState();
}

class _ShowcaseShellState extends State<ShowcaseShell> {
  int _index = 0;

  static const _screens = <Widget>[
    BasicsScreen(),
    LayoutScreen(),
    ListsScreen(),
    InteractionsScreen(),
    FormsScreen(),
    CartScreen(),
  ];

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.crop_square),
      label: 'База',
    ),
    NavigationDestination(
      icon: Icon(Icons.view_quilt_outlined),
      label: 'Сетка',
    ),
    NavigationDestination(
      icon: Icon(Icons.view_list),
      label: 'Списки',
    ),
    NavigationDestination(
      icon: Icon(Icons.touch_app),
      label: 'Жесты',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_outlined),
      label: 'Формы',
    ),
    NavigationDestination(
      icon: Icon(Icons.shopping_cart_outlined),
      label: 'Корзина',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: IndexedStack(index: _index, children: _screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: _destinations,
      ),
    );
  }
}
