import 'package:injectable/injectable.dart';

@lazySingleton
class ClockService {
  DateTime now() => DateTime.now();
}
