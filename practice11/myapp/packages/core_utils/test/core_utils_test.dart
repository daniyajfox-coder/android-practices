import 'package:core_utils/core_utils.dart';
import 'package:test/test.dart';

void main() {
  test('строит инициалы из первых двух слов', () {
    expect(initialsFor('Ada Lovelace Byron'), 'AL');
  });

  test('считает SHA-256', () {
    expect(
      sha256Hex('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });

  test('форматирует числовую сумму', () {
    expect(formatAmount(1200), isNotEmpty);
  });
}
