import 'package:my_math/my_math.dart';
import 'package:test/test.dart';

void main() {
  test('складывает числа', () {
    expect(add(19, 23), 42);
  });

  test('умножает числа', () {
    expect(multiply(6, 7), 42);
  });
}
