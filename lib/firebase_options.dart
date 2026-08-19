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
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can re-run the FlutterFire CLI to generate a target specific configuration.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can re-run the FlutterFire CLI to generate a target specific configuration.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can re-run the FlutterFire CLI to generate a target specific configuration.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAXs7huljdTeoqbEKl3Eza_SjjRux_vMGc',
    appId: '1:110659028570:web:8ce0d43d4bda3bbe42fa63',
    messagingSenderId: '110659028570',
    projectId: 'dit-app-dad7d',
    authDomain: 'dit-app-dad7d.firebaseapp.com',
    databaseURL: 'https://dit-app-dad7d.firebaseio.com',
    storageBucket: 'dit-app-dad7d.appspot.com',
    measurementId: 'G-LPPF38B909',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAXs7huljdTeoqbEKl3Eza_SjjRux_vMGc',
    appId: '1:110659028570:android:ae28a90424f492fb42fa63',
    messagingSenderId: '110659028570',
    projectId: 'dit-app-dad7d',
    databaseURL: 'https://dit-app-dad7d.firebaseio.com',
    storageBucket: 'dit-app-dad7d.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCOPf2R2XA7Oypw9EITvmDwykhxrL7b5y8',
    appId: '1:110659028570:ios:9fc3dfb5dede234642fa63',
    messagingSenderId: '110659028570',
    projectId: 'dit-app-dad7d',
    databaseURL: 'https://dit-app-dad7d.firebaseio.com',
    storageBucket: 'dit-app-dad7d.appspot.com',
    iosBundleId: 'com.mpcreativesoftware.dit',
  );
}
