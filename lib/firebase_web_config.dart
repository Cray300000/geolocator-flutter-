import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

class FirebaseWebConfig {
  FirebaseWebConfig({
    required this.options,
    required this.vapidKey,
  });

  final FirebaseOptions options;
  final String vapidKey;

  bool get isConfigured =>
      !options.appId.contains('REPLACE') && !vapidKey.contains('REPLACE');

  static Future<FirebaseWebConfig> load() async {
    final raw = await rootBundle.loadString('assets/firebase_web.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;

    final vapidKey = json.remove('vapidKey') as String;

    return FirebaseWebConfig(
      vapidKey: vapidKey,
      options: FirebaseOptions(
        apiKey: json['apiKey'] as String,
        appId: json['appId'] as String,
        messagingSenderId: json['messagingSenderId'] as String,
        projectId: json['projectId'] as String,
        authDomain: json['authDomain'] as String?,
        storageBucket: json['storageBucket'] as String?,
      ),
    );
  }
}
