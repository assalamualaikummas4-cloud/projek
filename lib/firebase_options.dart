import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static const FirebaseOptions _androidOptions = FirebaseOptions(
    apiKey: 'AIzaSyAH5LIBzjG5LSiSTb6FJZkeNoapHVab1Yk',
    appId: '1:184713156653:android:cc04fbba1e2a3df4a840a4',
    messagingSenderId: '184713156653',
    projectId: 'perpustakaan-salimy',
    storageBucket: 'perpustakaan-salimy.firebasestorage.app',
  );

  // iOS options: use project values. If you have an iOS app, replace `appId`
  // with the iOS `GoogleService-Info.plist` value. These values work as a
  // reasonable default for non-iOS runs.
  static const FirebaseOptions _iosOptions = FirebaseOptions(
    apiKey: 'AIzaSyAH5LIBzjG5LSiSTb6FJZkeNoapHVab1Yk',
    appId: '1:184713156653:ios:cc04fbba1e2a3df4a840a4',
    messagingSenderId: '184713156653',
    projectId: 'perpustakaan-salimy',
    storageBucket: 'perpustakaan-salimy.firebasestorage.app',
  );

  // Web options: fill with project values. If you have a web app config,
  // replace `appId` and `measurementId` accordingly.
  static const FirebaseOptions _webOptions = FirebaseOptions(
    apiKey: 'AIzaSyAH5LIBzjG5LSiSTb6FJZkeNoapHVab1Yk',
    appId: '1:184713156653:web:REPLACE_WITH_WEB_APPID',
    messagingSenderId: '184713156653',
    projectId: 'perpustakaan-salimy',
    authDomain: 'perpustakaan-salimy.firebaseapp.com',
    storageBucket: 'perpustakaan-salimy.firebasestorage.app',
    measurementId: null,
  );

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return _webOptions;
    }

    // Non-web platforms: default to Android options. Extend if you need
    // platform-specific configs for iOS, macOS, etc.
    return _androidOptions;
  }
}

// ==================== CARA ISI FIREBASE OPTIONS ====================
// 
// Langkah 1: Buka Firebase Console
//   - Pergi ke https://console.firebase.google.com
//   - Login dengan akun Google Anda
//   - Pilih project "ukk_salem" (atau nama project Anda)
//
// Langkah 2: Dapatkan konfigurasi Android
//   - Klik settings icon (gear) di kiri atas
//   - Pilih "Project Settings"  
//   - Scroll ke bawah ke section "Your apps"
//   - Klik pada Android app (jika belum ada, klik "Add app" dan pilih Android)
//   - Klik "google-services.json" download
//
// Langkah 3: Tukar nilai di atas
//   - API Key: Cari di firebase console atau di google-services.json (api_key > current_key)
//   - App ID: Dari google-services.json (app_id > mobilesdk_app_id)
//   - Messaging Sender ID: Dari firebase console dashboard atau google-services.json
//   - Project ID: Dari firebase console atau google-services.json (project_info > project_id)
//
// Langkah 4: Simpan dan jalankan
//   flutter pub get
//   flutter run
//
// ==================== ALTERNATIF: Gunakan FlutterFire CLI ====================
//
// Cara paling mudah adalah pakai FlutterFire CLI:
//   1. Install: dart pub global activate flutterfire_cli
//   2. Jalankan: flutterfire configure
//   3. CLI akan otomatis setup untuk Anda!
//
