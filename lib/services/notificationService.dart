// lib/notification_service.dart
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:goviya_driver/firebase/Getnotification.dart';
import 'package:goviya_driver/firebase/firebaseUserData.dart';
import 'package:goviya_driver/util/userData.dart';
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  // Changed to static
  static final FireNotificationService _fireNotificationService =
      FireNotificationService();
  static final _userService = FirestoreUserService();
  static String? _fcmToken;
  static Function(Map<String, dynamic>)? _onMessageCallback;

  // Initialize the notification service
  static Future<void> initialize() async {
    // Initialize time zones for scheduled notifications
    tz.initializeTimeZones();

    // Request permission
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Get and store FCM token
    _fcmToken = await _firebaseMessaging.getToken();
    print('FCM Token: $_fcmToken');

    String? userId = await getUserId();
    if (userId != null && _fcmToken != null) {
      await _userService.saveFCMToken(userId, _fcmToken!);
    }


    // Handle token refresh
    _firebaseMessaging.onTokenRefresh.listen((token) {
      _fcmToken = token;
      print('FCM Token refreshed: $token');
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps when app is terminated
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Handle notification tap when app was terminated
    _handleInitialMessage();
  }

  // Request permissions for notifications
  static Future<void> _requestPermissions() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      announcement: false,
    );
  }

  // Initialize local notifications
  static Future<void> _initializeLocalNotifications() async {
    // Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    if (Platform.isAndroid) {
      await _createNotificationChannel();
    }
  }

  // Create notification channel for Android
  static Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Handle foreground messages
  static void _handleForegroundMessage(RemoteMessage message) {
    print('Received foreground message: ${message.notification?.title}');

    // Show local notification when app is in foreground
    showLocalNotification(
      title: message.notification?.title ?? 'New Message',
      body: message.notification?.body ?? 'You have a new message',
      payload: message.data.toString(),
    );

    // Call custom callback if set
    if (_onMessageCallback != null) {
      _onMessageCallback!({
        'notification': {
          'title': message.notification?.title ?? 'No Title',
          'body': message.notification?.body ?? 'No Body',
        },
        'data': message.data,
      });
    }
  }

  // Handle notification tap
  static void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.notification?.title}');
    // Handle navigation based on notification data
  }

  // Handle initial message when app was terminated
  static Future<void> _handleInitialMessage() async {
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print(
        'App opened from terminated state: ${initialMessage.notification?.title}',
      );
      _handleNotificationTap(initialMessage);
    }
  }

  // Handle local notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');
    // Handle local notification tap
  }

  // Get FCM token
  static String? getToken() {
    return _fcmToken;
  }

  // Set callback for incoming messages
  static void setOnMessageCallback(Function(Map<String, dynamic>) callback) {
    _onMessageCallback = callback;
  }

  // Show local notification
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int? id,
  }) async {
    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final _firebaseService = FirestoreUserService();
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notificationId,
      title,
      body,
      platformDetails,
      payload: payload,
    );
    // Corrected access to _fireNotificationService
    String? userid = await getUserId();
    Map<String, dynamic> userdata = await _firebaseService.GetUserDetailById(
      userid!,
    );
    await _fireNotificationService.addNotification({
      'driver_id': userdata['id'],
      'title': title,
      'body': body,
    });
  }

  // // Show scheduled notification (FIXED)
  // static Future<void> showScheduledNotification({
  //   required String title,
  //   required String body,
  //   required DateTime scheduledTime,
  //   String? payload,
  //   int? id,
  // }) async {
  //   final notificationId = id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;

  //   const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
  //     'high_importance_channel',
  //     'High Importance Notifications',
  //     channelDescription: 'This channel is used for important notifications.',
  //     importance: Importance.high,
  //     priority: Priority.high,
  //   );

  //   const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
  //     presentAlert: true,
  //     presentBadge: true,
  //     presentSound: true,
  //   );

  //   const NotificationDetails platformDetails = NotificationDetails(
  //     android: androidDetails,
  //     iOS: iosDetails,
  //   );

  //   await _localNotifications.zonedSchedule(
  //     notificationId,
  //     title,
  //     body,
  //     tz.TZDateTime.from(scheduledTime, tz.local),
  //     platformDetails,
  //     payload: payload,
  //     androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //     //uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
  //   );
  // }

  // Show notification with custom sound
  static Future<void> showNotificationWithSound({
    required String title,
    required String body,
    String? payload,
    String? soundFileName,
  }) async {
    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.high,
          priority: Priority.high,
          sound:
              soundFileName != null
                  ? RawResourceAndroidNotificationSound(soundFileName)
                  : null,
        );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: soundFileName,
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notificationId,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  // Cancel specific notification
  static Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  // Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  // Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  // Create notification payload
  static Map<String, dynamic> createNotificationPayload({
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) {
    return {
      "to": token,
      "notification": {"title": title, "body": body},
      "data": data ?? {},
    };
  }
}
