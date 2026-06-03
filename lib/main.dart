import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import 'firebase_options.dart';
import 'firebase_web_config.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.android,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    final webConfig = await FirebaseWebConfig.load();
    await Firebase.initializeApp(options: webConfig.options);
    runApp(MyApp(webConfig: webConfig));
  } else {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.webConfig});

  final FirebaseWebConfig? webConfig;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCM Web Lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage(webConfig: webConfig),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.webConfig});

  final FirebaseWebConfig? webConfig;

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
  String? _setupHint;

  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
  }

  Future<void> _setupFirebaseMessaging() async {
    try {
      if (kIsWeb) {
        final config = widget.webConfig;
        if (config == null || !config.isConfigured) {
          setState(() {
            _setupHint = 'Edit assets/firebase_web.json:\n'
                '1. Firebase Console → Project Settings → Add Web app → copy appId\n'
                '2. Cloud Messaging → Web Push certificates → copy Key pair (VAPID)\n'
                '3. Hot restart the app (flutter run -d chrome)';
          });
          return;
        }
      }

      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        setState(() {
          _fcmError = kIsWeb
              ? 'Notification permission denied in browser.'
              : 'Notification permission denied on device.';
        });
        return;
      }

      final token = kIsWeb
          ? await _messaging.getToken(vapidKey: widget.webConfig!.vapidKey)
          : await _messaging.getToken();

      debugPrint('FCM Token: $token');
      setState(() => _fcmToken = token);

      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        setState(() => _fcmToken = newToken);
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ?? 'Notification';
        final body = message.notification?.body ?? message.data.toString();
        setState(() => _lastNotification = '$title: $body');
        debugPrint('Foreground message: $title');
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final title = message.notification?.title ?? 'Notification';
        final body = message.notification?.body ?? message.data.toString();
        setState(() => _lastNotification = '$title: $body');
      });

      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        final title = initial.notification?.title ?? 'Notification';
        final body = initial.notification?.body ?? initial.data.toString();
        setState(() => _lastNotification = '$title: $body');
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
        title: Text(kIsWeb ? 'FCM Web Lab' : 'FCM Lab App'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_setupHint != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber),
                ),
                child: Text(
                  _setupHint!,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],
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
            else if (_fcmError == null && _setupHint == null)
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
