import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return ios;
    } else {
      throw UnsupportedError('This platform is not supported');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCcZCnJGygpvwHMbb7fupIzIOem36KygsI",
    authDomain: "groupthnk-5.firebaseapp.com",
    projectId: "groupthnk-5",
    storageBucket: "groupthnk-5.firebasestorage.app",
    messagingSenderId: "383238268529",
    appId: "1:383238268529:web:828adde1a7af651f285dd0",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyDTKhM_bCsFFQGLy0uWwDKnd0PilBSsn9M",
    appId: "1:383238268529:android:d2bdadfa10b9581c285dd0",
    messagingSenderId: "383238268529",
    projectId: "groupthnk-5",
    storageBucket: "groupthnk-5.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyDYwWZ1SJV2D7tx9qhrovilB6-v-1wFC9Y",
    appId: "1:383238268529:ios:2f3d009008942e67285dd0",
    messagingSenderId: "383238268529",
    projectId: "groupthnk-5",
    storageBucket: "groupthnk-5.firebasestorage.app",
    iosBundleId: "com.example.groupthnk",
  );
}
