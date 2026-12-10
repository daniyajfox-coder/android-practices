import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  runApp(const UiKitPreviewApp());
}

class UiKitPreviewApp extends StatelessWidget {
  const UiKitPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: InfoCard(
            title: 'UI Kit',
            subtitle: 'Локальный пакет интерфейса',
          ),
        ),
      ),
    );
  }
}
