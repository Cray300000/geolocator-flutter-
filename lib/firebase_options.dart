import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for Android (from google-services.json).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'On web, call Firebase.initializeApp with options from firebase_web.json.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDZT1Ex7UAGEj773c-Z3zOcJ-BFigJYGu0',
    appId: '1:535356785558:android:2fcede0543dfe2b56953b7',
    messagingSenderId: '535356785558',
    projectId: 'yessssirrr-65a7e',
    storageBucket: 'yessssirrr-65a7e.firebasestorage.app',
  );
}
