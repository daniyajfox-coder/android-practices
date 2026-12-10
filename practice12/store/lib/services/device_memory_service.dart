import 'package:flutter/services.dart';

class DeviceMemoryService {
  const DeviceMemoryService();

  static const _channel = MethodChannel('ru.university.myapp/device');

  Future<int?> totalMemoryBytes() async {
    try {
      return await _channel.invokeMethod<int>('totalMemoryBytes');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
