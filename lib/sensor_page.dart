import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'notification_service.dart'; // Import the notification service
// ignore: unused_import
import 'messaging_service.dart'; // Import the messaging service

class SensorPage extends StatefulWidget {
  const SensorPage({Key? key}) : super(key: key);

  @override
  State<SensorPage> createState() => _SensorPageState();
}

class _SensorPageState extends State<SensorPage> with WidgetsBindingObserver {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  String status = "Loading...";
  double distance = 0.0;
  String motionStatus = "Loading...";
  bool _notificationShown = false;
  // ignore: unused_field
  bool _notificationsAllowed = true; // Default to true to simplify testing
  // ignore: unused_field
  bool _hasAskedForPermission =
      true; // Default to true to skip permission dialog initially
  Timer? _notificationCooldownTimer;
  // ignore: unused_field
  bool _isPageVisible = true; // Track if the page is visible
  StreamSubscription? _statusSubscription;
  StreamSubscription? _distanceSubscription;
  StreamSubscription? _motionSubscription;
  bool _motionNotificationShown = false;
  Timer? _motionCooldownTimer;
  bool _isRefreshing = false;
  DateTime _lastUpdated = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeNotifications();
    _listenToDatabase();
    _isPageVisible = true;
  }

  Future<void> _initializeNotifications() async {
    print("Initializing notification service");
    try {
      await NotificationService.instance.initialize();
    } catch (e) {
      print("Error initializing notifications: $e");
    }
  }

  @override
  void dispose() {
    _isPageVisible = false;
    _statusSubscription?.cancel();
    _distanceSubscription?.cancel();
    _motionSubscription?.cancel();
    _notificationCooldownTimer?.cancel();
    _motionCooldownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print("App lifecycle state changed to: $state");

    if (state == AppLifecycleState.resumed) {
      _isPageVisible = true;
      if (status == "FULL") {
        final canShowAgain =
            _notificationCooldownTimer == null ||
            !_notificationCooldownTimer!.isActive;
        if (canShowAgain) {
          setState(() {
            _notificationShown = false;
          });
          _showSystemNotification();
        }
      }
    } else if (state == AppLifecycleState.paused) {
      _isPageVisible = false;
    }
  }

  void _listenToDatabase() {
    print("Setting up database listeners");

    // Listen to distance
    _distanceSubscription = _database
        .child('sensor/distance')
        .onValue
        .listen(
          (event) {
            final data = event.snapshot.value;
            print("Distance data received: $data");
            if (data != null && mounted) {
              setState(() {
                distance = double.tryParse(data.toString()) ?? 0.0;
                _lastUpdated = DateTime.now();
              });
            }
          },
          onError: (error) {
            print("Error listening to distance: $error");
          },
        );

    // Listen to status
    _statusSubscription = _database
        .child('sensor/status')
        .onValue
        .listen(
          (event) {
            final data = event.snapshot.value;
            print("Status data received: $data");
            if (data != null) {
              final newStatus = data.toString().toUpperCase();
              print("Previous status: $status, new status: $newStatus");

              if (mounted) {
                // Update status in state
                setState(() {
                  status = newStatus;
                  _lastUpdated = DateTime.now();
                  if (newStatus != "FULL") {
                    _notificationShown = false;
                    _notificationCooldownTimer?.cancel();
                  }
                });

                // Check and show notification if status is FULL
                if (newStatus == "FULL") {
                  print("Status is FULL, triggering notification");
                  _showSystemNotification();
                }
              }
            }
          },
          onError: (error) {
            print("Error listening to status: $error");
          },
        );

    // Listen to motion
    _motionSubscription = _database
        .child('sensor/motion')
        .onValue
        .listen(
          (event) {
            final data = event.snapshot.value;
            print("Motion data received: $data");

            if (data != null && mounted) {
              final newMotionStatus = data.toString();
              print(
                "Previous motion: $motionStatus, New motion: $newMotionStatus",
              );

              if (newMotionStatus == "Tabung is shaken" &&
                  motionStatus == "Stable") {
                print("MOTION ALERT: Changed from Stable to shaken!");
                NotificationService.instance.showTabungShakingAlert();
              }

              setState(() {
                motionStatus = newMotionStatus;
                _lastUpdated = DateTime.now();
              });
            }
          },
          onError: (error) {
            print("Error listening to motion: $error");
          },
        );
  }

  void _showSystemNotification() async {
    if (_notificationShown) return;

    setState(() {
      _notificationShown = true;
    });

    try {
      await NotificationService.instance.showTabungFullAlert();
    } catch (e) {
      print("Error showing notification: $e");
      if (mounted) {
        setState(() {
          _notificationShown = false;
        });
      }
    }

    // Set a cooldown timer of 1 minute
    _notificationCooldownTimer?.cancel();
    _notificationCooldownTimer = Timer(const Duration(minutes: 1), () {
      if (mounted) {
        setState(() {
          _notificationShown = false;
        });
      }
    });
  }

  // ignore: unused_element
  void _showMotionNotification() async {
    if (_motionNotificationShown) return;

    print("Showing notification for Tabung is shaken");

    setState(() {
      _motionNotificationShown = true;
    });

    try {
      await NotificationService.instance.showTabungShakingAlert();
      print("Motion notification sent successfully");

      // Reset notification flag after 30 seconds
      _motionCooldownTimer?.cancel();
      _motionCooldownTimer = Timer(const Duration(seconds: 30), () {
        if (mounted) {
          setState(() {
            _motionNotificationShown = false;
          });
        }
      });
    } catch (e) {
      print("Error showing motion notification: $e");
      if (mounted) {
        setState(() {
          _motionNotificationShown = false;
        });
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refreshing data from the database
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _isRefreshing = false;
      _lastUpdated = DateTime.now();
    });
  }

  // Format the last updated time
  String _getLastUpdatedString() {
    final now = DateTime.now();
    final difference = now.difference(_lastUpdated);

    if (difference.inSeconds < 60) {
      return 'Updated just now';
    } else if (difference.inMinutes < 60) {
      return 'Updated ${difference.inMinutes} min ago';
    } else {
      return 'Updated ${difference.inHours} hours ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Sensor Monitor",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Stack(
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status summary
                    Card(
                      elevation: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.monitor,
                                    color: colorScheme.onPrimaryContainer,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Tabung Monitoring",
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _getLastUpdatedString(),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      colorScheme,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    _getStatusText(),
                                    style: TextStyle(
                                      color: _getStatusColor(colorScheme),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            // Current readings
                            Row(
                              children: [
                                Expanded(
                                  child: _buildMetricItem(
                                    title: "Distance",
                                    value: "${distance.toStringAsFixed(1)} cm",
                                    icon: Icons.straighten,
                                    color: colorScheme.primary,
                                    context: context,
                                  ),
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey.withOpacity(0.3),
                                ),
                                Expanded(
                                  child: _buildMetricItem(
                                    title: "Status",
                                    value: status,
                                    icon: Icons.analytics,
                                    color:
                                        status == "FULL"
                                            ? Colors.red
                                            : Colors.green,
                                    context: context,
                                  ),
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey.withOpacity(0.3),
                                ),
                                Expanded(
                                  child: _buildMetricItem(
                                    title: "Motion",
                                    value:
                                        motionStatus.contains("stable")
                                            ? "Stable"
                                            : "Alert",
                                    icon:
                                        motionStatus.contains("stable")
                                            ? Icons.accessibility_new
                                            : Icons.vibration,
                                    color:
                                        motionStatus.contains("stable")
                                            ? Colors.blue
                                            : Colors.orange,
                                    context: context,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Detailed cards
                    Text(
                      "DETAILED METRICS",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Distance Details Card
                    _buildDetailCard(
                      title: "Distance Measurement",
                      subtitle: "Current distance to tabung surface",
                      value: "${distance.toStringAsFixed(1)} cm",
                      icon: Icons.straighten,
                      color: colorScheme.primary,
                      context: context,
                      additionalInfo: _getDistanceInfo(),
                    ),

                    // Status Details Card
                    _buildDetailCard(
                      title: "Fill Status",
                      subtitle:
                          status == "FULL"
                              ? "Tabung has reached capacity"
                              : "Tabung has available capacity",
                      value: status,
                      icon: Icons.inventory_2,
                      color: status == "FULL" ? Colors.red : Colors.green,
                      context: context,
                      additionalInfo:
                          status == "FULL"
                              ? "Alert: Tabung needs to be emptied"
                              : "Status: Normal operation",
                    ),

                    // Motion Details Card
                    _buildDetailCard(
                      title: "Motion Detection",
                      subtitle:
                          motionStatus.contains("stable")
                              ? "No unusual movement detected"
                              : "Movement detected",
                      value: motionStatus,
                      icon:
                          motionStatus.contains("stable")
                              ? Icons.accessibility_new
                              : Icons.vibration,
                      color:
                          motionStatus.contains("stable")
                              ? Colors.blue
                              : Colors.orange,
                      context: context,
                      additionalInfo:
                          motionStatus.contains("stable")
                              ? "Tabung is in a stable position"
                              : "Warning: Unexpected movement detected",
                    ),
                  ],
                ),
              ),
            ),
            // Loading indicator during refresh
            if (_isRefreshing)
              Container(
                color: Colors.black.withOpacity(0.1),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
    required Color color,
    required BuildContext context,
    required String additionalInfo,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            if (additionalInfo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(_getInfoIcon(value), size: 16, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        additionalInfo,
                        style: textTheme.bodySmall?.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getStatusText() {
    if (status == "FULL") {
      return "ALERT";
    } else if (motionStatus.contains("shaken")) {
      return "WARNING";
    } else {
      return "NORMAL";
    }
  }

  Color _getStatusColor(ColorScheme colorScheme) {
    if (status == "FULL") {
      return Colors.red;
    } else if (motionStatus.contains("shaken")) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  IconData _getInfoIcon(String value) {
    if (value == "FULL" || value.contains("shaken")) {
      return Icons.warning_amber;
    } else {
      return Icons.info_outline;
    }
  }

  String _getDistanceInfo() {
    if (distance < 5) {
      return "Very close to sensor - tabung is nearly empty";
    } else if (distance < 10) {
      return "Medium distance - tabung is partially filled";
    } else {
      return "Far from sensor - tabung is filling up";
    }
  }
}
