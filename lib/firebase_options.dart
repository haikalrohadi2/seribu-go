// Nilai dari FlutterFire CLI (flutterfire configure) untuk proyek seribugo.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Firebase hanya disiapkan untuk web dan Android.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCGzgRqQMTzE5UpCt35Kov9cTkCktTnI2s',
    appId: '1:538953870666:web:5ed0a7bd18d90493af25b3',
    messagingSenderId: '538953870666',
    projectId: 'seribugo',
    authDomain: 'seribugo.firebaseapp.com',
    storageBucket: 'seribugo.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCPKZGlEfrQGTFaCuUVMqagcK3aFyPKjhU',
    appId: '1:538953870666:android:33db5dbcc4f35d1caf25b3',
    messagingSenderId: '538953870666',
    projectId: 'seribugo',
    storageBucket: 'seribugo.firebasestorage.app',
  );
}
