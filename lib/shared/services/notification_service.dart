// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/timezone.dart' as tz;
// import 'package:timezone/data/latest.dart' as tz_init;
import 'package:flutter/material.dart';
import 'dart:io' show Platform;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  // final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> init() async {
    // Notifications are temporarily disabled due to compatibility issues
    debugPrint('Notifications are temporarily disabled');
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    // Notifications are temporarily disabled
    debugPrint('Notification would show: $title - $body');
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // Notifications are temporarily disabled
    debugPrint('Notification would be scheduled for: $scheduledDate');
  }

  Future<void> cancelNotification(int id) async {
    // Notifications are temporarily disabled
    debugPrint('Notification $id would be cancelled');
  }

  Future<void> cancelAllNotifications() async {
    // Notifications are temporarily disabled
    debugPrint('All notifications would be cancelled');
  }
}
