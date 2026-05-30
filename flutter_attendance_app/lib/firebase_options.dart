// ============================================================
// firebase_options.dart — Configuration Firebase CJM
// Généré et mis à jour manuellement
// ============================================================
 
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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions non configuré pour cette plateforme.',
        );
    }
  }
 
  // ✅ Configuration WEB
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBED5KV1kGmj4Bw3miignF_6_y3lbhjH50',
    appId: '1:573984619951:web:37509b094958eaa4cd035a',
    messagingSenderId: '573984619951',
    projectId: 'club-attendance-b5fce',
    storageBucket: 'club-attendance-b5fce.firebasestorage.app',
    authDomain: 'club-attendance-b5fce.firebaseapp.com',
  );
 
  // ✅ Configuration ANDROID
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBED5KV1kGmj4Bw3miignF_6_y3lbhjH50',
    appId: '1:573984619951:android:d4e1c6006b28a34bcd035a',
    messagingSenderId: '573984619951',
    projectId: 'club-attendance-b5fce',
    storageBucket: 'club-attendance-b5fce.firebasestorage.app',
  );
 
  // Configuration iOS (pas utilisée pour l'instant)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBED5KV1kGmj4Bw3miignF_6_y3lbhjH50',
    appId: '1:573984619951:ios:d4e1c6006b28a34bcd035a',
    messagingSenderId: '573984619951',
    projectId: 'club-attendance-b5fce',
    storageBucket: 'club-attendance-b5fce.firebasestorage.app',
    iosBundleId: 'com.example.clubAttendance',
  );
}