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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for android - '
          'run `flutterfire configure` first.',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS - '
          'run `flutterfire configure` first.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCf6MUG4RsJ8VspPEqE4LS6XQlg_fN9OK8',
    appId: '1:137749948789:web:2c752491bd08a75e78cb3c',
    messagingSenderId: '137749948789',
    projectId: 'modul13-firebase-6ce1a',
    authDomain: 'modul13-firebase-6ce1a.firebaseapp.com',
    storageBucket: 'modul13-firebase-6ce1a.firebasestorage.app',
  );
}
