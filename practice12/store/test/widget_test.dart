import 'package:flutter_test/flutter_test.dart';
import 'package:store/main.dart';

void main() {
  testWidgets('основной экран приложения отображает раздел изображений', (
    tester,
  ) async {
    await tester.pumpWidget(const StoreApp());
    await tester.pump();
    expect(find.text('Изображения'), findsOneWidget);
    expect(find.text('Плотности экрана'), findsOneWidget);
  });
}
