import 'dart:convert';

import 'package:flutter/services.dart';

import '../gen/assets.gen.dart';

class Country {
  const Country({
    required this.name,
    required this.code,
    required this.flag,
    required this.dialCode,
  });

  final String name;
  final String code;
  final String flag;
  final String dialCode;

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name'] as String,
      code: json['code'] as String,
      flag: json['flag'] as String,
      dialCode: json['dialCode'] as String,
    );
  }
}

class City {
  const City({
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String region;
  final double? latitude;
  final double? longitude;

  factory City.fromCsv(String line) {
    final fields = _parseCsvRecord(line);
    if (fields.length != 4) {
      throw FormatException('Некорректная запись города: $line');
    }
    return City(
      name: fields[0].trim(),
      region: fields[1].trim(),
      latitude: double.tryParse(fields[2].trim()),
      longitude: double.tryParse(fields[3].trim()),
    );
  }
}

List<String> _parseCsvRecord(String line) {
  final fields = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var index = 0; index < line.length; index++) {
    final character = line[index];
    if (character == '"') {
      if (quoted && index + 1 < line.length && line[index + 1] == '"') {
        field.write('"');
        index++;
      } else {
        quoted = !quoted;
      }
    } else if (character == ',' && !quoted) {
      fields.add(field.toString());
      field.clear();
    } else {
      field.write(character);
    }
  }
  if (quoted) {
    throw const FormatException('Незакрытое поле CSV в записи города.');
  }
  fields.add(field.toString());
  return fields;
}

class FaqItem {
  const FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: json['question'] as String,
      answer: json['answer'] as String,
    );
  }
}

class TrafficTicket {
  const TrafficTicket({
    required this.title,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.image,
  });

  final String title;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String image;

  factory TrafficTicket.fromJson(Map<String, dynamic> json) {
    return TrafficTicket(
      title: json['title'] as String,
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: json['correctIndex'] as int,
      image: json['image'] as String,
    );
  }
}

// Бандл передаётся параметром, поэтому в тестах вместо rootBundle можно подставить свой AssetBundle.
class AssetRepository {
  const AssetRepository();

  Future<List<Country>> loadCountries(AssetBundle bundle) async {
    final source = await bundle.loadString(Assets.data.countries);
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(Country.fromJson)
        .toList(growable: false);
  }

  Future<List<City>> loadCities(AssetBundle bundle) async {
    final source = await bundle.loadString(Assets.data.cities);
    final lines = const LineSplitter().convert(source);
    return lines
        .skip(1)
        .where((line) => line.trim().isNotEmpty)
        .map(City.fromCsv)
        .where((city) => city.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<FaqItem>> loadFaq(AssetBundle bundle) async {
    final source = await bundle.loadString(Assets.data.faq);
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(FaqItem.fromJson)
        .toList(growable: false);
  }

  Future<String> loadPrivacy(AssetBundle bundle) {
    return bundle.loadString(Assets.legal.privacy);
  }

  Future<List<TrafficTicket>> loadTrafficTickets(AssetBundle bundle) async {
    final source = await bundle.loadString(Assets.data.trafficTickets);
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(TrafficTicket.fromJson)
        .toList(growable: false);
  }
}
