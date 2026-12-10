import 'package:firebase_messaging/firebase_messaging.dart';

class PushNotificationsService {
  Future<NotificationSettings> requestPermission() {
    return FirebaseMessaging.instance.requestPermission();
  }

  Stream<RemoteMessage> get foregroundMessages => FirebaseMessaging.onMessage;

  Future<String?> getToken() {
    return FirebaseMessaging.instance.getToken();
  }
}
