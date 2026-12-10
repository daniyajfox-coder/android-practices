import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';
import 'package:myapp/widgets/context_examples.dart';
import 'package:myapp/widgets/keys_examples.dart';

void main() {
  testWidgets('Главный экран банка отображается', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    expect(find.text('Мой банк'), findsOneWidget);
    expect(find.text('Мои карты'), findsOneWidget);
    expect(find.text('Последние операции'), findsOneWidget);
  });

  testWidgets('Переключение вкладки открывает примеры виджетов', (
    tester,
  ) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Flutter с нуля'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Stateless и Stateful'), findsOneWidget);
    expect(find.text('Flutter с нуля'), findsOneWidget);
  });

  testWidgets('Демонстрация ключей отображается', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ColorKeyExperiment()),
        ),
      ),
    );
    expect(find.text('Без ключей: цвет остается на позиции'), findsOneWidget);
    expect(find.text('С ValueKey: цвет следует за элементом'), findsOneWidget);
    await tester.tap(find.text('Поменять с ключами'));
    await tester.pumpAndSettle();
    expect(find.text('С ValueKey: цвет следует за элементом'), findsOneWidget);
  });

  testWidgets('ObjectKey переносит состояние записи', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ObjectKeyCatalog())),
    );
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    var values = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .map((item) => item.value)
        .toList();
    expect(values, [true, false]);

    await tester.tap(find.text('Поменять записи'));
    await tester.pumpAndSettle();
    values = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .map((item) => item.value)
        .toList();
    expect(values, [false, true]);
  });

  testWidgets('Кнопка отмены меняет состояние действия', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: UndoActionButton())),
    );
    await tester.tap(find.text('Показать SnackBar'));
    await tester.pumpAndSettle();
    expect(find.text('Состояние: выполнено'), findsOneWidget);
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
    expect(find.text('Состояние: отменено'), findsOneWidget);
  });

  testWidgets('Свайп создает повторную операцию', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    final transaction = find.text('Продукты');
    await tester.ensureVisible(transaction);
    await tester.pumpAndSettle();
    await tester.drag(transaction, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Продукты'), findsNWidgets(2));
    expect(find.text('Только что'), findsOneWidget);
  });

  testWidgets('Дублирование GlobalKey выявляется и исправляется', (
    tester,
  ) async {
    final duplicateKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Form(key: duplicateKey, child: const Text('Первая форма')),
              Form(key: duplicateKey, child: const Text('Вторая форма')),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isA<FlutterError>());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Form(
                key: GlobalKey<FormState>(),
                child: const Text('Первая форма'),
              ),
              Form(
                key: GlobalKey<FormState>(),
                child: const Text('Вторая форма'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Маршрут получает переданные аргументы', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    await tester.tap(find.text('Контекст'));
    await tester.pumpAndSettle();
    final routeButton = find.text('Открыть маршрут с аргументами');
    await tester.scrollUntilVisible(
      routeButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(routeButton);
    await tester.pumpAndSettle();
    await tester.tap(routeButton);
    await tester.pumpAndSettle();
    expect(find.text('Параметры из ContextScreen'), findsOneWidget);
  });
}
