import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class SensorBackgroundService {
  static final SensorBackgroundService _instance = SensorBackgroundService._();
  static SensorBackgroundService get instance => _instance;

  bool _isRunning = false;
  late DatabaseReference _sensorRef;
  late DatabaseReference _motionRef;
  StreamSubscription<DatabaseEvent>? _statusSubscription;
  StreamSubscription<DatabaseEvent>? _motionSubscription;
  Timer? _monitorTimer;

  SensorBackgroundService._() {
    _sensorRef = FirebaseDatabase.instance.ref().child('sensor/status');
    _motionRef = FirebaseDatabase.instance.ref().child('sensor/motion');
  }

  Future<void> initialize() async {
    if (_isRunning) return;

    try {
      // Initialize Firebase if needed
      await Firebase.initializeApp();

      // Start monitoring
      await startMonitoring();

      print('SensorBackgroundService initialized');
    } catch (e) {
      print('Error initializing SensorBackgroundService: $e');
    }
  }

  Future<void> startMonitoring() async {
    if (_isRunning) return;

    try {
      // Initialize notifications
      await NotificationService.instance.initialize();

      // Set up database listeners
      _setupDatabaseListener();
      _setupMotionListener();

      // Set up periodic status check
      _startPeriodicStatusCheck();

      _isRunning = true;
      print('Sensor monitoring started');

      // Do an immediate status check
      await checkStatus();
    } catch (e) {
      print('Error starting monitoring: $e');
    }
  }

  void _setupDatabaseListener() {
    // Cancel any existing subscription
    _statusSubscription?.cancel();

    // Start a new subscription
    _statusSubscription = _sensorRef.onValue.listen(
      (event) async {
        if (event.snapshot.exists) {
          final status = event.snapshot.value.toString().toUpperCase();
          print('Database status update: $status');

          // Get previous status from shared preferences
          final prefs = await SharedPreferences.getInstance();
          final previousStatus = prefs.getString('last_status') ?? '';

          // Update stored status
          await prefs.setString('last_status', status);

          // If status changed to FULL, show notification
          if (status == 'FULL' && previousStatus != 'FULL') {
            print('Status changed to FULL, showing notification');
            await NotificationService.instance.showTabungFullAlert();

            // Record notification time
            await prefs.setInt(
              'last_notification_time',
              DateTime.now().millisecondsSinceEpoch,
            );
          }
        }
      },
      onError: (error) {
        print('Error in database listener: $error');
      },
    );
  }

  void _setupMotionListener() {
    // Cancel any existing subscription
    _motionSubscription?.cancel();

    // Start a new subscription
    _motionSubscription = _motionRef.onValue.listen(
      (event) async {
        if (event.snapshot.exists) {
          final motion = event.snapshot.value.toString();
          print('Database motion update: $motion');

          // Get previous motion from shared preferences
          final prefs = await SharedPreferences.getInstance();
          final previousMotion = prefs.getString('last_motion') ?? '';

          // Update stored motion
          await prefs.setString('last_motion', motion);

          // If motion changed to "Tabung is shaken", show notification
          if (motion == 'Tabung is shaken' &&
              previousMotion != 'Tabung is shaken') {
            print('Motion changed to "Tabung is shaken", showing notification');
            await NotificationService.instance.showTabungShakingAlert();

            // Record notification time
            await prefs.setInt(
              'last_motion_notification_time',
              DateTime.now().millisecondsSinceEpoch,
            );
          }
        }
      },
      onError: (error) {
        print('Error in motion listener: $error');
      },
    );
  }

  void _startPeriodicStatusCheck() {
    // Cancel existing timer if any
    _monitorTimer?.cancel();

    // Set up a new timer to check status every 15 minutes
    _monitorTimer = Timer.periodic(Duration(minutes: 15), (timer) async {
      await checkStatus();
      await checkMotion();
    });
  }

  Future<void> checkStatus() async {
    try {
      final snapshot = await _sensorRef.get();

      if (snapshot.exists) {
        final status = snapshot.value.toString().toUpperCase();
        print('Manual status check: $status');

        // Get shared preferences for status and notification timing
        final prefs = await SharedPreferences.getInstance();
        final lastStatus = prefs.getString('last_status') ?? '';
        final lastNotificationTime =
            prefs.getInt('last_notification_time') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;

        // Update stored status
        await prefs.setString('last_status', status);

        // Show notification if:
        // 1. Status is FULL
        // 2. Either previous status wasn't FULL OR it's been at least 2 hours since last notification
        if (status == 'FULL' &&
            (lastStatus != 'FULL' ||
                now - lastNotificationTime > 30 * 60 * 1000)) {
          print('Status is FULL, showing notification');
          await NotificationService.instance.showTabungFullAlert();

          // Update notification time
          await prefs.setInt('last_notification_time', now);
        }
      }
    } catch (e) {
      print('Error checking status: $e');
    }
  }

  Future<void> checkMotion() async {
    try {
      final snapshot = await _motionRef.get();

      if (snapshot.exists) {
        final motion = snapshot.value.toString();
        print('Manual motion check: $motion');

        // Get shared preferences for motion and notification timing
        final prefs = await SharedPreferences.getInstance();
        final lastMotion = prefs.getString('last_motion') ?? '';
        final lastMotionNotificationTime =
            prefs.getInt('last_motion_notification_time') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;

        // Update stored motion
        await prefs.setString('last_motion', motion);

        // Show notification if:
        // 1. Motion is "tabung is shaken"
        // 2. Either previous motion wasn't "tabung is shaken" OR it's been at least 2 hours since last notification
        if (motion == 'Tabung is shaken' &&
            (lastMotion != 'Tabung is shaken' ||
                now - lastMotionNotificationTime > 30 * 60 * 1000)) {
          print('Motion is "Tabung is shaken", showing notification');
          await NotificationService.instance.showTabungShakingAlert();

          // Update notification time
          await prefs.setInt('last_motion_notification_time', now);
        }
      }
    } catch (e) {
      print('Error checking motion: $e');
    }
  }

  void stop() {
    _statusSubscription?.cancel();
    _motionSubscription?.cancel();
    _monitorTimer?.cancel();
    _isRunning = false;
    print('Sensor monitoring stopped');
  }
}
