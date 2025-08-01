import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: unused_import
import 'package:flutter/foundation.dart';
import 'notification_service.dart';
// ignore: unused_import
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

// This must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase
  await Firebase.initializeApp();

  print("Handling a background message: ${message.messageId}");

  // Check for FULL status
  if (message.data.containsKey('status') &&
      message.data['status'].toString().toUpperCase() == 'FULL') {
    await NotificationService.instance.showTabungFullAlert();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_status', 'FULL');
    await prefs.setInt(
      'last_notification_time',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // Add check for motion status
  if (message.data.containsKey('motion') &&
      message.data['motion'].toString() == 'Tabung is shaken') {
    await NotificationService.instance.showTabungShakingAlert();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_motion', 'Tabung is shaken');
    await prefs.setInt(
      'last_motion_notification_time',
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class MessagingService {
  static final MessagingService _instance = MessagingService._();
  static MessagingService get instance => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  bool _isInitialized = false;

  MessagingService._();

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize Firebase if not already done
      await Firebase.initializeApp();

      // Set the background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Request notification permissions
      await _requestPermissions();

      // Set foreground notification presentation options
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Listen for messages when app is in foreground
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Listen for when app is opened from a notification when in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Get initial message if app was opened from notification when terminated
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleInitialMessage(initialMessage);
      }

      // Subscribe to topic
      await _messaging.subscribeToTopic('tabung_alerts');

      // Get token and store it
      await _getAndStoreToken();

      _isInitialized = true;
      print('MessagingService initialized successfully');
    } catch (e) {
      print('Error initializing MessagingService: $e');
    }
  }

  Future<void> _requestPermissions() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: true,
      );

      print(
        'Firebase Messaging permission status: ${settings.authorizationStatus}',
      );
    } catch (e) {
      print('Error requesting permissions: $e');
    }
  }

  Future<void> _getAndStoreToken() async {
    try {
      final token = await _messaging.getToken();
      print('FCM Token: $token');

      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', token);

        // Store token in Realtime Database (optional, if you have a users node)
        // final userId = FirebaseAuth.instance.currentUser?.uid;
        // if (userId != null) {
        //   await FirebaseDatabase.instance
        //       .ref()
        //       .child('users/$userId/fcmToken')
        //       .set(token);
        // }
      }
    } catch (e) {
      print('Error getting FCM token: $e');
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Got a message in foreground: ${message.messageId}');

    // Check for FULL status
    if (message.data.containsKey('status') &&
        message.data['status'].toString().toUpperCase() == 'FULL') {
      await NotificationService.instance.showTabungFullAlert();
    }

    // Add check for motion status
    if (message.data.containsKey('motion') &&
        message.data['motion'].toString() == 'Tabung is shaken') {
      await NotificationService.instance.showTabungShakingAlert();
    }
  }

  Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
    print('App opened from notification: ${message.messageId}');
  }

  Future<void> _handleInitialMessage(RemoteMessage message) async {
    print(
      'App opened from terminated state via notification: ${message.messageId}',
    );
  }

  // Method to simulate a message for testing
  Future<void> simulateMessageForTesting({
    String? status,
    String? motion,
  }) async {
    if (status == 'FULL') {
      await NotificationService.instance.showTabungFullAlert();
    }
    if (motion == 'Tabung is shaken') {
      await NotificationService.instance.showTabungShakingAlert();
    }
  }

  // Add a method to handle motion changes directly
  Future<void> handleMotionChange(
    String newMotion,
    String previousMotion,
  ) async {
    if (newMotion == 'Tabung is shaken' && previousMotion == 'stable') {
      await NotificationService.instance.showTabungShakingAlert();

      // Store the motion state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_motion', newMotion);
      await prefs.setInt(
        'last_motion_notification_time',
        DateTime.now().millisecondsSinceEpoch,
      );
    }
  }
}
