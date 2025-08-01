import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'notification_service.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: unused_import
import 'dart:convert';
// ignore: unused_import
import 'package:flutter/foundation.dart';

// This needs to be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await NotificationService.instance.showTabungFullAlert();
  print("Handling a background message: ${message.messageId}");
}

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._();
  static FirebaseService get instance => _instance;
  bool _isInitialized = false;
  late DatabaseReference _sensorStatusRef;
  Timer? _periodicTimer;

  FirebaseService._() {
    _sensorStatusRef = FirebaseDatabase.instance.ref().child('sensor/status');
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize Firebase
      await Firebase.initializeApp();

      // Initialize notifications
      await NotificationService.instance.initialize();

      // Set up FCM
      await _setupFCM();

      // Set up database listener
      _setupDatabaseListener();

      // Start periodic background check
      _startPeriodicCheck();

      _isInitialized = true;
      print('Firebase Service initialized successfully');
    } catch (e) {
      print('Error initializing Firebase Service: $e');
    }
  }

  Future<void> _setupFCM() async {
    // Set up the background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permission
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      criticalAlert: true,
    );

    print('User granted permission: ${settings.authorizationStatus}');

    // Get the token
    final token = await FirebaseMessaging.instance.getToken();
    print('FCM Token: $token');

    // Save token to shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token ?? '');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print('Got a message whilst in the foreground!');
      await NotificationService.instance.showTabungFullAlert();
    });

    // Handle when app is opened from notification when in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      print('App opened from notification!');
    });
  }

  void _setupDatabaseListener() {
    _sensorStatusRef.onValue.listen(
      (event) async {
        if (event.snapshot.exists) {
          final status = event.snapshot.value.toString().toUpperCase();
          print('Status update detected: $status');

          // Save the current status
          final prefs = await SharedPreferences.getInstance();
          final oldStatus = prefs.getString('last_status') ?? '';
          await prefs.setString('last_status', status);

          // Save the timestamp
          await prefs.setInt(
            'last_status_time',
            DateTime.now().millisecondsSinceEpoch,
          );

          // If status changed to FULL, show notification
          if (status == "FULL" && oldStatus != "FULL") {
            await NotificationService.instance.showTabungFullAlert();
          }
        }
      },
      onError: (error) {
        print('Error in database listener: $error');
      },
    );
  }

  void _startPeriodicCheck() {
    // Cancel any existing timer
    _periodicTimer?.cancel();

    // Check every 15 minutes
    _periodicTimer = Timer.periodic(Duration(minutes: 15), (timer) async {
      await checkStatus();
    });
  }

  Future<void> checkStatus() async {
    try {
      final snapshot = await _sensorStatusRef.get();

      if (snapshot.exists) {
        final status = snapshot.value.toString().toUpperCase();
        print('Status check: $status');

        final prefs = await SharedPreferences.getInstance();
        final lastChecked = prefs.getInt('last_status_time') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;

        // If it's been more than 30 minutes since our last check
        if (now - lastChecked > 30 * 60 * 1000) {
          await prefs.setString('last_status', status);
          await prefs.setInt('last_status_time', now);

          if (status == "FULL") {
            await NotificationService.instance.showTabungFullAlert();
          }
        }
      }
    } catch (e) {
      print('Error checking status: $e');
    }
  }
}
