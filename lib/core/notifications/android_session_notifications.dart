import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin _notifications =
    FlutterLocalNotificationsPlugin();
bool _initialized = false;

const AndroidNotificationChannel _sessionChannel = AndroidNotificationChannel(
  'pomodoro_sessions',
  'Sesi Pomodoro',
  description: 'Notifikasi ketika sesi fokus atau istirahat selesai.',
  importance: Importance.high,
);

Future<void> initializeSessionNotifications() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initializationSettings = InitializationSettings(
    android: androidSettings,
  );
  await _notifications.initialize(initializationSettings);

  await _notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(_sessionChannel);
  _initialized = true;
}

Future<bool> requestSessionNotificationPermission() async {
  if (kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      !_initialized) {
    return false;
  }

  final implementation = _notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  return await implementation?.requestNotificationsPermission() ?? false;
}

Future<void> showSessionNotification({
  required String title,
  required String body,
}) async {
  if (kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android ||
      !_initialized) {
    return;
  }

  const androidDetails = AndroidNotificationDetails(
    'pomodoro_sessions',
    'Sesi Pomodoro',
    channelDescription: 'Notifikasi ketika sesi fokus atau istirahat selesai.',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
  );
  const details = NotificationDetails(android: androidDetails);

  await _notifications.show(1001, title, body, details);
}
