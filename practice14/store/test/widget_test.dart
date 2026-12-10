import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store/main.dart';

void main() {
  testWidgets('Первый экран открыт', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    expect(find.text('Контейнеры и геометрия'), findsOneWidget);
  });

  testWidgets('Открывается корзина', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    await tester.tap(find.text('Корзина'));
    await tester.pumpAndSettle();
    expect(find.text('Городской рюкзак'), findsOneWidget);
    expect(find.text('Перейти к оплате'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'SALE500');
    await tester.tap(find.text('Применить'));
    await tester.pump();
    expect(find.text('Промокод SALE500 применён'), findsOneWidget);
  });

  testWidgets('Разделы практики доступны', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    await tester.tap(find.text('Сетка'));
    await tester.pumpAndSettle();
    expect(find.text('Строки, колонки и автоперенос'), findsOneWidget);
    await tester.tap(find.text('Списки'));
    await tester.pumpAndSettle();
    expect(find.text('Списки и прокрутка'), findsOneWidget);
    await tester.tap(find.text('Жесты'));
    await tester.pumpAndSettle();
    expect(find.text('Интерактивность и жесты'), findsOneWidget);
    await tester.tap(find.text('Формы'));
    await tester.pumpAndSettle();
    expect(find.text('Формы и валидация'), findsOneWidget);
  });

  testWidgets('Пароль проверяется внутри Form', (tester) async {
    await tester.pumpWidget(const WidgetPracticeApp());
    await tester.tap(find.text('Формы'));
    await tester.pumpAndSettle();

    final passwordField = find.byType(TextFormField).first;
    await tester.enterText(passwordField, 'abc');
    await tester.tap(find.text('Проверить пароль'));
    await tester.pump();
    expect(find.text('Минимум 8 символов'), findsOneWidget);

    await tester.enterText(passwordField, 'strongpass1');
    await tester.tap(find.text('Проверить пароль'));
    await tester.pump();
    expect(find.text('Пароль соответствует требованиям'), findsOneWidget);
  });
}
