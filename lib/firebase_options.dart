import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions hanya dikonfigurasi untuk platform Web.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAiy_pdJUnVDz9sDrIygUvMK03W7Qj09-0',
    appId: 'TEMPEL_APP_ID_DARI_FIREBASE_CONSOLE_DI_SINI',
    messagingSenderId: '862051273873',
    projectId: 'heels-rent',
    authDomain: 'heels-rent.firebaseapp.com',
    storageBucket: 'heels-rent.firebasestorage.app',
  );
}