import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ⚠️ GANTI dengan konfigurasi Firebase project Anda sendiri
  // Buka https://console.firebase.google.com → Project Settings → Your apps
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:YOUR_APP_ID:android:YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pesantren-khoirul-huda',
    storageBucket: 'pesantren-khoirul-huda.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:YOUR_APP_ID:ios:YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pesantren-khoirul-huda',
    storageBucket: 'pesantren-khoirul-huda.appspot.com',
    iosClientId: 'YOUR_IOS_CLIENT_ID',
    iosBundleId: 'com.khoirulhuda.pesantren',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: '1:YOUR_APP_ID:web:YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'pesantren-khoirul-huda',
    storageBucket: 'pesantren-khoirul-huda.appspot.com',
    authDomain: 'pesantren-khoirul-huda.firebaseapp.com',
  );
}

// Firestore Collections
class FirestoreCollections {
  static const String users = 'users';
  static const String santri = 'santri';
  static const String nilai = 'nilai';
  static const String prediksi = 'prediksi';
  static const String rapor = 'rapor';
  static const String jadwalPelajaran = 'jadwal_pelajaran';
  static const String mataPelajaran = 'mata_pelajaran';
  static const String notifikasi = 'notifikasi';
}

// User Roles
class UserRole {
  static const String admin = 'admin';
  static const String guru = 'guru';
  static const String waliSantri = 'wali_santri';
}
