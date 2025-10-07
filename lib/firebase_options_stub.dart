// Temporary stub for Firebase options (Firebase packages disabled due to compatibility issues)
class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String authDomain;
  final String storageBucket;
  final String? databaseURL;
  final String? iosBundleId;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.authDomain,
    required this.storageBucket,
    this.databaseURL,
    this.iosBundleId,
  });
}

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // This is a stub - will be replaced when Firebase packages are enabled
    throw UnsupportedError(
      'Firebase packages are currently disabled due to handleThenable compatibility issues.\n'
      'Please follow the setup guide in FIREBASE_SETUP.md to configure Firebase properly.',
    );
  }

  // Firebase configuration for mealkits-4a262 project (DEMO VALUES - REPLACE WITH REAL ONES)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_web_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:web:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
    storageBucket: 'mealkits-4a262.appspot.com',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',  // Your Realtime Database URL
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_android_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:android:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
    storageBucket: 'mealkits-4a262.appspot.com',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_ios_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:ios:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
    storageBucket: 'mealkits-4a262.appspot.com',
    iosBundleId: 'com.example.assignment',
    databaseURL: 'https://mealkits-4a262-default-rtdb.firebaseio.com/',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC_demo_macos_key',  // You'll need to get this from Firebase Console
    appId: '1:123456789:macos:demo',
    messagingSenderId: '123456789',
    projectId: 'mealkits-4a262',
    authDomain: 'mealkits-4a262.firebaseapp.com',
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