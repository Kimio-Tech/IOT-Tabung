import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
// ignore: unused_import
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_service.dart';
// ignore: unused_import
import 'firebase_service.dart';
// ignore: unused_import
import 'background_service.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'messaging_service.dart';
import 'sensor_background_service.dart';
import 'sensor_monitor.dart'; // Import SensorMonitor
import 'sign_in_page.dart';
import 'sign_up_page.dart';
import 'home_page.dart';
import 'authentication.dart';
import 'search.dart';
import 'sensor_page.dart' as sensors;
// ignore: unused_import
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

// This must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase
  await Firebase.initializeApp();

  // Show notification
  await NotificationService.instance.showTabungFullAlert();

  print("Handled a background message: ${message.messageId}");
}

Future<void> main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notification service first
  await NotificationService.instance.initialize();

  // Start sensor monitoring
  await SensorMonitor.instance.startMonitoring();

  // Initialize background service
  await SensorBackgroundService.instance.initialize();

  // Initialize messaging service
  await MessagingService.instance.initialize();

  // Set up foreground message handling
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message in foreground: ${message.messageId}');

    // Check for data payload
    if (message.data.isNotEmpty) {
      print('Message data: ${message.data}');

      // Check for motion status
      if (message.data.containsKey('motion') &&
          message.data['motion'] == 'tabung is shaken') {
        NotificationService.instance.showTabungShakingAlert();
      }

      // Check for tabung status
      if (message.data.containsKey('status') &&
          message.data['status'].toString().toUpperCase() == 'FULL') {
        NotificationService.instance.showTabungFullAlert();
      }
    }

    // Check for notification payload
    if (message.notification != null) {
      print('Notification title: ${message.notification!.title}');
      print('Notification body: ${message.notification!.body}');
    }
  });

  // Check if user is already logged in
  final bool wasLoggedIn = await Authentication().wasLoggedIn();

  // Run the app
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(initialRoute: wasLoggedIn ? '/home' : '/signin'),
    ),
  );
}

// ignore: unused_element
Future<void> _checkInitialStatus() async {
  try {
    final snapshot =
        await FirebaseDatabase.instance.ref().child('sensor/status').get();
    if (snapshot.exists) {
      final status = snapshot.value.toString().toUpperCase();

      if (status == "FULL") {
        // Get shared preferences
        final prefs = await SharedPreferences.getInstance();
        final lastNotified = prefs.getInt('last_notified_time') ?? 0;
        final now = DateTime.now().millisecondsSinceEpoch;

        // Only notify if it's been at least 5 minutes
        if (now - lastNotified > 1 * 60 * 1000) {
          await NotificationService.instance.showTabungFullAlert();
          await prefs.setInt('last_notified_time', now);
        }
      }
    }
  } catch (e) {
    print('Error checking initial status: $e');
  }
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({Key? key, required this.initialRoute}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the theme provider
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Tabung App',
      navigatorKey:
          navigatorKey, // Use the navigator key defined in notification_service.dart
      theme: themeProvider.getTheme(),
      initialRoute: initialRoute,
      routes: {
        '/signin': (context) => const SignInPage(),
        '/signup': (context) => const SignUpPage(),
        '/home': (context) => const HomePage(),
        '/search': (context) => const SearchPage(),
        '/sensor': (context) => const sensors.SensorPage(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Authentication().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const HomePage();
        }
        return const SignInPage();
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
