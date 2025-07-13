import 'package:firebase_messaging/firebase_messaging.dart';

class AppNotification {
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  AppNotification({
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
  });

  // You can add a factory constructor to create an AppNotification from a RemoteMessage
  factory AppNotification.fromRemoteMessage(RemoteMessage message) {
    return AppNotification(
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? 'No Body',
      data: message.data,
      timestamp: message.sentTime ?? DateTime.now(),
    );
  }
}
