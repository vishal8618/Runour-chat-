// File generated manually from FlutterFire native config.
// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase options have not been configured for web.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Firebase options are only configured for Android and iOS.',
        );
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBym_VQfMIl5fzp6kYnaSdJfAjNLw6tZ60',
    appId: '1:253789198375:android:21211e2fb317c5b9109602',
    messagingSenderId: '253789198375',
    projectId: 'rumour-chat-e57e6',
    storageBucket: 'rumour-chat-e57e6.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAsV_uT8_cUTKJx4r9yswRNcttxXCbyTPA',
    appId: '1:253789198375:ios:e55b8ce4cb954c6b109602',
    messagingSenderId: '253789198375',
    projectId: 'rumour-chat-e57e6',
    storageBucket: 'rumour-chat-e57e6.firebasestorage.app',
    iosBundleId: 'app.voiceclub.rumour',
  );
}
