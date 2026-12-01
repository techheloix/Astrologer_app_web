import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyCpJ-E77NFFOo90sI0Et8Izu4EklrH4ALE",
    projectId: "astrodev-guru",
    storageBucket: "astrodev-guru.firebasestorage.app",
    messagingSenderId: "473937220027",
    appId: "1:473937220027:android:d9e450fb843b92141e349e",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyBNWnN2vKDFSOtxh5yiFxaYsxts",
    appId: "1:3810621:ios:50ef1a4a2bd8342b312",
    messagingSenderId: "381086206621",
    projectId: "astroway-diploy",
    storageBucket: "astroway-diploy.appspot.com",
    iosBundleId: 'com.user.astrodevguru',
    measurementId: "G-KBPRBBZRYC",
  );
}
