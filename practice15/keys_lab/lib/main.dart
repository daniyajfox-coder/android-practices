import 'package:material_ui/material_ui.dart';

import 'screens/root_shell.dart';

void main() {
  runApp(const KeysLabApp());
}

class KeysLabApp extends StatelessWidget {
  const KeysLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ключи во Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const RootShell(),
    );
  }
}
