import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('отображает информационную карточку', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InfoCard(title: 'Mobile App', subtitle: 'Dependencies'),
        ),
      ),
    );

    expect(find.text('Mobile App'), findsOneWidget);
  });
}
