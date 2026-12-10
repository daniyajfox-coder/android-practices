import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:store/services/asset_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const jsonAssets = [
    'assets/data/countries.json',
    'assets/data/faq.json',
    'assets/data/theme_config.json',
    'assets/data/region_rules.json',
    'assets/data/traffic_tickets.json',
    'assets/animations/loading.json',
    'assets/animations/tab_pulse.json',
    'assets/animations/like.json',
    'assets/animations/delivery_preparing.json',
    'assets/animations/delivery_courier.json',
    'assets/animations/delivery_done.json',
    'assets/animations/confetti.json',
  ];

  test('все JSON-файлы имеют корректный синтаксис и корневые данные', () async {
    for (final path in jsonAssets) {
      final source = await rootBundle.loadString(path);
      final decoded = jsonDecode(source);
      expect(decoded, isNotNull, reason: path);
    }
  });

  test('каталог стран содержит 190 записей с полями кода', () async {
    final decoded = jsonDecode(
      await rootBundle.loadString('assets/data/countries.json'),
    ) as List<dynamic>;
    expect(decoded, hasLength(190));
    for (final item in decoded) {
      final country = item as Map<String, dynamic>;
      expect(country['name'], isA<String>());
      expect(country['code'], isA<String>());
      expect(country['flag'], isA<String>());
      expect(country['dialCode'], isA<String>());
    }
  });

  test('FAQ, тема и региональный справочник имеют ожидаемые поля', () async {
    final faq = jsonDecode(
      await rootBundle.loadString('assets/data/faq.json'),
    ) as List<dynamic>;
    expect(faq, isNotEmpty);
    for (final item in faq) {
      final entry = item as Map<String, dynamic>;
      expect(entry['question'], isA<String>());
      expect(entry['answer'], isA<String>());
    }

    final theme = jsonDecode(
      await rootBundle.loadString('assets/data/theme_config.json'),
    ) as Map<String, dynamic>;
    expect(theme['name'], isA<String>());
    expect(theme['primary'], isA<String>());

    final regions = jsonDecode(
      await rootBundle.loadString('assets/data/region_rules.json'),
    ) as Map<String, dynamic>;
    expect(regions['regions'], isA<List<dynamic>>());
  });

  test('CSV содержит не менее 1100 городов с координатами', () async {
    final csv = await rootBundle.loadString('assets/data/cities.csv');
    final rows = const LineSplitter().convert(csv);
    expect(rows.first, 'city,region,latitude,longitude');
    final cities = rows
        .skip(1)
        .where((row) => row.trim().isNotEmpty)
        .map(City.fromCsv)
        .toList(growable: false);
    expect(cities, hasLength(greaterThanOrEqualTo(1100)));
    for (final city in cities) {
      expect(city.name, isNotEmpty);
      expect(city.region, isNotEmpty);
      expect(city.latitude, isNotNull);
      expect(city.longitude, isNotNull);
      expect(city.latitude, inInclusiveRange(-90, 90));
      expect(city.longitude, inInclusiveRange(-180, 180));
    }
  });

  test('CSV корректно читает запятые внутри названия города', () {
    final city = City.fromCsv('"Город, район",Регион,12.5,45.6');
    expect(city.name, 'Город, район');
    expect(city.region, 'Регион');
    expect(city.latitude, 12.5);
    expect(city.longitude, 45.6);
  });

  test('билеты ПДД содержат ответы и доступные изображения', () async {
    final tickets = jsonDecode(
      await rootBundle.loadString('assets/data/traffic_tickets.json'),
    ) as List<dynamic>;
    expect(tickets, isNotEmpty);
    for (final item in tickets) {
      final ticket = item as Map<String, dynamic>;
      expect(ticket['question'], isA<String>());
      expect(ticket['options'], isA<List<dynamic>>());
      expect(ticket['correctIndex'], isA<int>());
      await rootBundle.load(ticket['image'] as String);
    }
  });

  test('Lottie JSON содержит композиции и слои', () async {
    final animations = jsonAssets.where((item) => item.contains('animations'));
    for (final path in animations) {
      final composition =
          jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
      expect(composition['v'], isA<String>(), reason: path);
      expect(composition['layers'], isA<List<dynamic>>(), reason: path);
    }
  });

  test('вложенные изображения и SVG доступны в AssetBundle', () async {
    for (var index = 1; index <= 10; index++) {
      final number = index.toString().padLeft(2, '0');
      await rootBundle.load('assets/images/gallery/photo_$number.webp');
    }
    for (final path in [
      'assets/images/traffic/stop.png',
      'assets/images/traffic/speed.png',
      'assets/images/traffic/yield.png',
      'assets/icons/badges/star.svg',
      'assets/icons/badges/medal.svg',
      'assets/icons/badges/heart.svg',
      'assets/icons/badges/shield.svg',
      'assets/icons/badges/bolt.svg',
      'assets/icons/badges/gift.svg',
    ]) {
      await rootBundle.load(path);
    }
  });

  test('основные шрифты и плотности включены в AssetBundle', () async {
    await rootBundle.load('assets/fonts/Lato-Regular.ttf');
    await rootBundle.load('assets/fonts/RobotoSlab-Regular.otf');
    await rootBundle.load('assets/fonts/my_icons.ttf');
    await rootBundle.load('assets/images/promo.png');
    await rootBundle.load('assets/images/2.0x/promo.png');
    await rootBundle.load('assets/images/3.0x/promo.png');
    await rootBundle.load('packages/shared_ui/assets/SharedBrand-Regular.ttf');
    await rootBundle.load('packages/shared_ui/assets/brand_logo.svg');
  });
}
