import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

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
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Firebase configuration for mealkits-4a262 project
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'demo-web-key',  // Replace with your actual API key from Firebase Console
    appId: '1:demo:web:demo',  // Replace with your actual App ID
    messagingSenderId: 'demo-sender-id',  // Replace with your actual sender ID
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
    storageBucket: 'mealkits-4a262.appspot.com',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_android_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:android:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    storageBucket: 'mealkits-4a262.appspot.com',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_ios_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:ios:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    storageBucket: 'mealkits-4a262.appspot.com',
    iosBundleId: 'com.example.assignment',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_macos_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:macos:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    storageBucket: 'mealkits-4a262.appspot.com',
    iosBundleId: 'com.example.assignment',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_windows_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:windows:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
    storageBucket: 'mealkits-4a262.appspot.com',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );
}