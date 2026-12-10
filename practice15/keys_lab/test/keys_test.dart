import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keys_lab/models/key_factory.dart';

class ProductEntity {}

class OrderEntity {}

void main() {
  test('Сверка учитывает тип и ключ', () {
    expect(Widget.canUpdate(const Text('Старое'), const Text('Новое')), isTrue);
    expect(
      Widget.canUpdate(
        const Text('Старое', key: ValueKey('first')),
        const Text('Новое', key: ValueKey('second')),
      ),
      isFalse,
    );
    expect(
      Widget.canUpdate(const Text('Текст'), const Icon(Icons.add)),
      isFalse,
    );
  });

  testWidgets('Одинаковый GlobalKey вызывает ошибку', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            Text('Первый', key: key),
            Text('Второй', key: key),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isA<FlutterError>());
  });

  test('Фабрика создаёт ключи по типу и ID', () {
    expect(
      KeyFactory.forEntity<ProductEntity>('42'),
      KeyFactory.forEntity<ProductEntity>('42'),
    );
    expect(
      KeyFactory.forEntity<ProductEntity>('42'),
      isNot(KeyFactory.forEntity<OrderEntity>('42')),
    );
  });
}
