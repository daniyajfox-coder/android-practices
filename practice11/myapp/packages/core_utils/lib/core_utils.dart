import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';

String initialsFor(String value) {
  final words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  return words.take(2).map((word) => word[0].toUpperCase()).join();
}

String formatAmount(num value) {
  return NumberFormat.decimalPattern('en').format(value);
}

String currentDateLabel() {
  return DateFormat('yyyy-MM-dd').format(clock.now());
}

String sha256Hex(String value) {
  return sha256.convert(utf8.encode(value)).toString();
}
