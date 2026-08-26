// File generated for the Finova app based on the Firebase project config.
// This mirrors what `flutterfire configure` would produce.
//
// Usage:
//   import 'firebase_options.dart';
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS. '
          'Add an iOS app in the Firebase console and run flutterfire configure.',
        );
      default:
        // Fall back to the Android config so the app still boots on
        // desktop targets during development.
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA7dQv8FxwM5ioFJS7d5IW2v6qvyjN2qUM',
    appId: '1:642033457950:web:b73c0d9c16845c20ddc70f',
    messagingSenderId: '642033457950',
    projectId: 'finova-9be2f',
    authDomain: 'finova-9be2f.firebaseapp.com',
    databaseURL: 'https://finova-9be2f-default-rtdb.firebaseio.com',
    storageBucket: 'finova-9be2f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA7dQv8FxwM5ioFJS7d5IW2v6qvyjN2qUM',
    appId: '1:642033457950:android:b73c0d9c16845c20ddc70f',
    messagingSenderId: '642033457950',
    projectId: 'finova-9be2f',
    databaseURL: 'https://finova-9be2f-default-rtdb.firebaseio.com',
    storageBucket: 'finova-9be2f.firebasestorage.app',
  );
}
