// File generated from google-services.json for the Android target.
// If you later add iOS/Web, run `flutterfire configure` to regenerate
// this file with the additional platform blocks.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not configured. Run `flutterfire configure` to add it.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not configured. Run `flutterfire configure` to add it.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Values sourced directly from android/app/google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAYZYjSV2rZOgQNy0YBqsGPyZeWQXHsg-A',
    appId: '1:1029536904401:android:0cf9914ea396f99fda01f0',
    messagingSenderId: '1029536904401',
    projectId: 'crypto-mining-tycoon-7ab62',
    storageBucket: 'crypto-mining-tycoon-7ab62.firebasestorage.app',
  );
}
