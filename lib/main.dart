import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Location & FCM App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  String? _fcmToken;
  String? _lastNotification;
  Position? _position;
  String? _locationError;
  String? _fcmError;

  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
  }

  Future<void> _setupFirebaseMessaging() async {
    try {
      await _messaging.requestPermission();

      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
      setState(() => _fcmToken = token);

      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        setState(() => _fcmToken = newToken);
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final body = message.notification?.body ?? message.data.toString();
        setState(() => _lastNotification = body);
        debugPrint('Foreground message: ${message.notification?.title}');
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final body = message.notification?.body ?? message.data.toString();
        setState(() => _lastNotification = body);
      });

      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        setState(() {
          _lastNotification =
              initial.notification?.body ?? initial.data.toString();
        });
      }
    } catch (e) {
      setState(() => _fcmError = e.toString());
    }
  }

  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    return Geolocator.getCurrentPosition();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _locationError = null;
      _position = null;
    });
    try {
      final position = await _determinePosition();
      setState(() => _position = position);
    } catch (e) {
      setState(() => _locationError = e.toString());
    }
  }

  void _copyToken() {
    if (_fcmToken != null) {
      Clipboard.setData(ClipboardData(text: _fcmToken!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('FCM token copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('FCM Lab App'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'FCM Device Token',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_fcmError != null)
              Text(_fcmError!, style: const TextStyle(color: Colors.red)),
            if (_fcmToken != null)
              SelectableText(
                _fcmToken!,
                style: const TextStyle(fontSize: 12),
              )
            else if (_fcmError == null)
              const Text('Loading token...'),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _fcmToken == null ? null : _copyToken,
              child: const Text('Copy token for Firebase Console'),
            ),
            const Divider(height: 32),
            Text(
              'Last notification',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _lastNotification ?? 'No notification received yet',
              style: TextStyle(
                color: _lastNotification == null ? Colors.grey : null,
              ),
            ),
            const Divider(height: 32),
            Text(
              'Location',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_locationError != null)
              Text(_locationError!, style: const TextStyle(color: Colors.red)),
            if (_position != null) ...[
              Text('Lat: ${_position!.latitude.toStringAsFixed(4)}'),
              Text('Lng: ${_position!.longitude.toStringAsFixed(4)}'),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _fetchLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Get Location'),
            ),
          ],
        ),
      ),
    );
  }
}
