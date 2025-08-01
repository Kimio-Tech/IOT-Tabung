import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';
import 'dart:async';
// ignore: unused_import
import 'dart:typed_data';
import 'package:flutter/material.dart';

// Define a global navigation key to use for navigation from notifications
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Notification IDs
  static const int tabungFullNotificationId = 1;

  NotificationService._internal();

  Future<void> initialize() async {
    print("NotificationService: Initializing...");

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    final iosSettings = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _notificationsPlugin.initialize(initializationSettings);
      _isInitialized = true;

      if (Platform.isAndroid) {
        const channel = AndroidNotificationChannel(
          'tabung_alerts',
          'Tabung Alerts',
          description: 'Notifications for tabung status',
          importance: Importance.high,
        );

        await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(channel);
      }
    } catch (e) {
      print("NotificationService: Initialization error - $e");
      _isInitialized = false;
    }
  }

  // Handle notification tap
  // ignore: unused_element
  void _onNotificationTapped(NotificationResponse response) {
    print("NotificationService: Notification tapped - ${response.payload}");

    if (response.payload != null) {
      if (response.payload == 'sensor_page') {
        navigatorKey.currentState?.pushNamed('/sensor');
      }
    }
  }

  // Show a notification when the tabung is full
  Future<void> showTabungFullAlert() async {
    if (!_isInitialized) {
      print("NotificationService: Cannot show notification - not initialized");
      return;
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        'tabung_alerts',
        'Tabung Alerts',
        channelDescription: 'Notifications for tabung status',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails();

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        1,
        'Tabung Full',
        'Please check the status.',
        notificationDetails,
      );

      print("NotificationService: System notification shown successfully");
    } catch (e) {
      print("NotificationService: Error showing notification - $e");
    }
  }

  // Show a notification when the tabung is shaking
  Future<void> showTabungShakingAlert() async {
    if (!_isInitialized) {
      print("NotificationService: Cannot show notification - not initialized");
      return;
    }

    print("NotificationService: Attempting to show shaking notification");

    try {
      final androidDetails = AndroidNotificationDetails(
        'tabung_alerts',
        'Tabung Alerts',
        channelDescription: 'Notifications for tabung motion',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails();

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        2,
        'Motion Alert',
        'Tabung is being shaken!',
        notificationDetails,
      );

      print("NotificationService: Motion notification shown successfully");
    } catch (e) {
      print("NotificationService: Error showing motion notification - $e");
    }
  }

  // Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  showCustomNotification({
    required String title,
    required String message,
    required payload,
  }) {}
}
