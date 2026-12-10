import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keys_lab/main.dart';
import 'package:keys_lab/screens/dashboard_screen.dart';
import 'package:keys_lab/screens/global_screen.dart';
import 'package:keys_lab/screens/storage_screen.dart';
import 'package:keys_lab/screens/lists_screen.dart';
import 'package:keys_lab/screens/reparent_screen.dart';

void main() {
  testWidgets('Открывает экран ключей', (tester) async {
    await tester.pumpWidget(const KeysLabApp());
    expect(find.text('Локальные ключи и списки'), findsOneWidget);
    await tester.tap(find.text('GlobalKey').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('GlobalKey и геометрия'), findsOneWidget);
  });

  testWidgets('Находит кнопку заказа по ключу', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StorageScreen()));
    final checkout = find.byKey(const ValueKey('btn_checkout'));
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    for (var i = 0; i < 6; i++) {
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pump();
    }
    expect(checkout, findsOneWidget);
  });

  testWidgets('Сохраняет состояние при раскрытии карточки', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.tap(find.text('Неделя').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Развернуть').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Период: Неделя · состояние сохраняется при раскрытии'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Свернуть').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Период: Неделя · состояние сохраняется при раскрытии'),
      findsOneWidget,
    );
  });

  testWidgets('Без ключа состояние переходит на соседний элемент', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ListsScreen()));
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.tap(find.text('Удалить первую плитку'));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
  });

  testWidgets('ValueKey сохраняет состояние своей плитки', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ListsScreen()));
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.tap(find.text('Удалить первую плитку'));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isFalse);
  });

  testWidgets('Панель фильтров сохраняет состояние при переносе', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ReparentScreen()));
    await tester.tap(find.text('Шторка'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Со скидкой'));
    await tester.pump();
    await tester.tap(find.text('Готово'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final tile = find.ancestor(
      of: find.text('Со скидкой'),
      matching: find.byType(CheckboxListTile),
    );
    expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
  });

  testWidgets('Подсветка не блокирует целевую кнопку', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GlobalScreen()));
    await tester.tap(find.text('Показать подсказку').first);
    await tester.pump();
    expect(
      find.text('Нажмите на кнопку, чтобы добавить товар в корзину.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Добавить в корзину'));
    await tester.pump();
    expect(find.text('Товар добавлен в корзину'), findsOneWidget);
  });
}
