import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> checkTabungStatus() async {
  try {
    await Firebase.initializeApp();
    await NotificationService.instance.initialize();

    final snapshot =
        await FirebaseDatabase.instance.ref().child('sensor/status').get();

    if (snapshot.exists) {
      final status = snapshot.value.toString().toUpperCase();
      if (status == "FULL") {
        await NotificationService.instance.showTabungFullAlert();
      }
    }
  } catch (e) {
    print('Background task error: $e');
  }
}
