import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/notifications/android_session_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeSessionNotifications();
  await requestSessionNotificationPermission();
  runApp(const PomodoroApp());
}
