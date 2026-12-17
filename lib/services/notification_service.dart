import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final FirebaseMessaging _messaging;

  NotificationService({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  Future<NotificationSettings> requestPermission() {
    return _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<NotificationSettings> getSettings() {
    return _messaging.getNotificationSettings();
  }

  // SIGAC API utiliza actualmente FCM registration tokens.
  // TODO: Evaluar la migración integral a Firebase Installation ID.
  Future<String?> getToken() {
    // ignore: deprecated_member_use
    return _messaging.getToken();
  }

  Stream<String> get onTokenRefresh {
    // ignore: deprecated_member_use
    return _messaging.onTokenRefresh;
  }

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<RemoteMessage?> getInitialMessage() {
    return _messaging.getInitialMessage();
  }
}
