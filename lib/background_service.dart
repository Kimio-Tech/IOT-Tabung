import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class BackgroundService {
  static final BackgroundService _instance = BackgroundService._();
  static BackgroundService get instance => _instance;

  bool _isRunning = false;
  late DatabaseReference _sensorRef;
  StreamSubscription<DatabaseEvent>? _statusSubscription;
  Timer? _periodicTimer;

  BackgroundService._() {
    _sensorRef = FirebaseDatabase.instance.ref().child('sensor/status');
  }

  Future<void> initialize() async {
    if (_isRunning) return;

    try {
      // Initialize Firebase if needed
      await Firebase.initializeApp();

      // Start monitoring
      await startMonitoring();

      print('BackgroundService initialized');
    } catch (e) {
      print('Error initializing BackgroundService: $e');
    }
  }

  Future<void> startMonitoring() async {
    if (_isRunning) return;

    try {
      _isRunning = true;
      await NotificationService.instance.initialize();

      // Set up database listener
      _setupDatabaseListener();

      // Start periodic check
      _startPeriodicCheck();

      // Do initial check
      await checkStatus();

      print('Background monitoring started');
    } catch (e) {
      print('Error starting monitoring: $e');
      _isRunning = false;
    }
  }

  void _setupDatabaseListener() {
    // Cancel any existing subscription
    _statusSubscription?.cancel();

    // Set up a new subscription
    _statusSubscription = _sensorRef.onValue.listen(
      (event) async {
        final data = event.snapshot.value;
        if (data != null) {
          final status = data.toString().toUpperCase();
          print('Background service detected status: $status');

          // Get previous status from SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          final previousStatus = prefs.getString('last_status') ?? '';
          final lastNotificationTime =
              prefs.getInt('last_notification_time') ?? 0;
          final now = DateTime.now().millisecondsSinceEpoch;

          // Update stored status
          await prefs.setString('last_status', status);

          // Show notification if status is FULL and either:
          // 1. Previous status wasn't FULL, or
          // 2. It's been more than 1 hour since last notification
          if (status == "FULL" &&
              (previousStatus != "FULL" ||
                  now - lastNotificationTime > 60 * 60 * 1000)) {
            await NotificationService.instance.showTabungFullAlert();

            // Update notification time
            await prefs.setInt('last_notification_time', now);
          }
        }
      },
      onError: (error) {
        print('Error in database listener: $error');
      },
    );
  }

  void _startPeriodicCheck() {
    // Cancel existing timer
    _periodicTimer?.cancel();

    // Check every 15 minutes
    _periodicTimer = Timer.periodic(Duration(minutes: 15), (timer) async {
      await checkStatus();
    });
  }

  Future<void> checkStatus() async {
    try {
      final snapshot = await _sensorRef.get();

      if (snapshot.exists) {
        final status = snapshot.value.toString().toUpperCase();
        print('Manual status check: $status');

        // Get shared preferences
        final prefs = await SharedPreferences.getInstance();
        final previousStatus = prefs.getString('last_status') ?? '';
        final lastNotificationTime =
            prefs.getInt('last_notification_time') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;

        // Update stored status
        await prefs.setString('last_status', status);

        // Show notification if status is FULL and either:
        // 1. Previous status wasn't FULL, or
        // 2. It's been more than 1 hour since last notification
        if (status == "FULL" &&
            (previousStatus != "FULL" ||
                now - lastNotificationTime > 60 * 60 * 1000)) {
          await NotificationService.instance.showTabungFullAlert();

          // Update notification time
          await prefs.setInt('last_notification_time', now);
        }
      }
    } catch (e) {
      print('Error checking status: $e');
    }
  }

  void stopMonitoring() {
    _statusSubscription?.cancel();
    _periodicTimer?.cancel();
    _isRunning = false;
    print('Background monitoring stopped');
  }
}
