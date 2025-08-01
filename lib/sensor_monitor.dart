import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorMonitor {
  static final SensorMonitor _instance = SensorMonitor._();
  static SensorMonitor get instance => _instance;

  Timer? _timer;
  StreamSubscription<DatabaseEvent>? _statusSubscription;
  StreamSubscription<DatabaseEvent>? _motionSubscription;
  bool _isMonitoring = false;
  String _lastStatus = "";
  String _lastMotion = "";
  DateTime? _lastNotificationTime;
  DateTime? _lastMotionNotificationTime;

  SensorMonitor._();

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;

    _isMonitoring = true;
    print('Starting sensor monitoring...');

    // Initialize notification service
    await NotificationService.instance.initialize();

    // Start real-time listener
    _startRealtimeListener();

    // Check immediately
    await _checkStatus();

    // Then check every 15 seconds
    _timer = Timer.periodic(const Duration(seconds: 15), (_) async {
      await _checkStatus();
    });
  }

  void _startRealtimeListener() {
    // Cancel existing subscriptions
    _statusSubscription?.cancel();
    _motionSubscription?.cancel();

    // Listen to status changes
    _statusSubscription = FirebaseDatabase.instance
        .ref()
        .child('sensor/status')
        .onValue
        .listen(
          (event) async {
            if (event.snapshot.exists) {
              final status = event.snapshot.value.toString().toUpperCase();
              print(
                'Real-time status update: $status (previous: $_lastStatus)',
              );

              // If status is FULL and either:
              // 1. Previous status wasn't FULL, or
              // 2. It's been more than 2 minutes since last notification
              final now = DateTime.now();
              final shouldNotify =
                  status == "FULL" &&
                  (_lastStatus != "FULL" ||
                      (_lastNotificationTime == null ||
                          now.difference(_lastNotificationTime!).inMinutes >=
                              2));

              if (shouldNotify) {
                print('Showing notification for FULL status...');
                await _showNotification();
              }

              _lastStatus = status;
            }
          },
          onError: (error) {
            print('Error in real-time listener: $error');
          },
        );

    // Listen to motion changes
    _motionSubscription = FirebaseDatabase.instance
        .ref()
        .child('sensor/motion')
        .onValue
        .listen(
          (event) async {
            if (event.snapshot.exists) {
              final newMotion = event.snapshot.value.toString();
              print('Motion update: $newMotion (previous: $_lastMotion)');

              // IMPORTANT CHANGE: Check for exact string "Tabung is shaken"
              if (newMotion == "Tabung is shaken" &&
                  _lastMotion != "Tabung is shaken") {
                print(
                  'Motion changed to "Tabung is shaken" - showing notification',
                );
                await _showMotionNotification();
              }

              _lastMotion = newMotion;
            }
          },
          onError: (error) {
            print('Error in motion listener: $error');
          },
        );
  }

  Future<void> _checkStatus() async {
    try {
      final snapshot =
          await FirebaseDatabase.instance.ref().child('sensor/status').get();

      if (snapshot.exists) {
        final status = snapshot.value.toString().toUpperCase();
        print('Periodic status check: $status (previous: $_lastStatus)');

        // If status is FULL and either:
        // 1. Previous status wasn't FULL, or
        // 2. It's been more than 2 minutes since last notification
        final now = DateTime.now();
        final shouldNotify =
            status == "FULL" &&
            (_lastStatus != "FULL" ||
                (_lastNotificationTime == null ||
                    now.difference(_lastNotificationTime!).inMinutes >= 1));

        if (shouldNotify) {
          print('Showing notification for FULL status...');
          await _showNotification();
        }

        _lastStatus = status;

        // Save status to shared preferences for persistence
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('last_status', status);
      }
    } catch (e) {
      print('Error checking status: $e');
    }
  }

  Future<void> _showNotification() async {
    await NotificationService.instance.showTabungFullAlert();
    _lastNotificationTime = DateTime.now();

    // Save notification time to shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'last_notification_time',
      _lastNotificationTime!.millisecondsSinceEpoch,
    );
  }

  Future<void> _showMotionNotification() async {
    // Check if we should show a notification (avoid spam)
    final now = DateTime.now();
    final shouldNotify =
        _lastMotionNotificationTime == null ||
        now.difference(_lastMotionNotificationTime!).inMinutes >= 2;

    if (shouldNotify) {
      print('Showing notification for SHAKING status...');
      await NotificationService.instance.showTabungShakingAlert();
      _lastMotionNotificationTime = now;

      // Save notification time to shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'last_motion_notification_time',
        _lastMotionNotificationTime!.millisecondsSinceEpoch,
      );
    }
  }

  void stopMonitoring() {
    _timer?.cancel();
    _statusSubscription?.cancel();
    _motionSubscription?.cancel();
    _isMonitoring = false;
    print('Sensor monitoring stopped');
  }
}
