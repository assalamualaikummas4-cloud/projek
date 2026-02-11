# 🔥 Firebase Setup Guide untuk UKK Salem

Panduan lengkap mengintegrasikan Firebase ke project Flutter ini.

## 📋 Prerequisites

Sebelum memulai, pastikan Anda memiliki:
- ✅ Google Account (untuk Firebase Console)
- ✅ Firebase Project sudah dibuat
- ✅ Flutter SDK sudah terinstall

## 🚀 Langkah-Langkah Setup

### **1️⃣ Dapatkan Firebase Credentials**

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project Anda
3. Klik ⚙️ (Settings) → **Project Settings**
4. Scroll ke bagian "Your apps" dan cari app Android Anda
5. Download file `google-services.json`

Jika belum ada Android app:
- Klik **Add App** → Pilih **Android**
- Masukkan Package Name: `com.example.ukk_salem`
- Ikuti instruksi sampai download `google-services.json`

### **2️⃣ Upload google-services.json**

Letakkan file `google-services.json` di:
```
ukk_salem/android/app/google-services.json
```

### **3️⃣ Update firebase_options.dart**

Buka `lib/firebase_options.dart` dan ganti placeholder values:

```dart
class DefaultFirebaseOptions {
  static const FirebaseOptions _androidOptions = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',           // ← Ganti
    appId: 'YOUR_ANDROID_APP_ID',             // ← Ganti
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',  // ← Ganti
    projectId: 'YOUR_PROJECT_ID',             // ← Ganti
  );
}
```

**Cara mendapatkan nilai:**
- Buka `google-services.json` yang sudah di-download
- Cari di bagian `client.api_key` (untuk `apiKey`)
- Cari di bagian `client.app_id` (untuk `appId`)
- Cari di bagian `project_info.project_id` (untuk `projectId`)
- Cari di bagian `project_info.firebase_database_url` (opsional)

### **4️⃣ Install Dependencies**

```bash
flutter pub get
```

### **5️⃣ Build & Run**

```bash
flutter run
```

---

## 🎯 Alternatif: Gunakan FlutterFire CLI (Recommended)

Cara paling mudah dan otomatis:

```bash
# 1. Install FlutterFire CLI
dart pub global activate flutterfire_cli

# 2. Jalankan konfigurasi
flutterfire configure

# 3. Pilih Firebase project Anda
# 4. Pilih platforms (Android)
# 5. Done! ✅
```

CLI ini akan otomatis:
- Download `google-services.json`
- Update `firebase_options.dart`
- Setup Gradle configuration

---

## 📂 File-File yang Sudah Ditambahkan

```
lib/
├── firebase_options.dart       ← Firebase configuration (EDIT INI!)
├── firebase_service.dart       ← Firebase service class
├── main.dart                   ← Updated dengan Firebase init
└── ...

android/
├── build.gradle.kts            ← Updated dengan google-services plugin
└── app/
    ├── build.gradle.kts        ← Updated dengan google-services plugin
    └── google-services.json    ← DOWNLOAD & LETAKKAN DI SINI!
```

---

## 📡 Fitur Firebase yang Tersedia

### **Authentication**
- Login dengan username/password
- Register user baru
- Retrieve user role

### **Firestore Database**
- **Collections:**
  - `books` - Data buku
  - `members` - Data anggota/pengguna
  - `transactions` - Riwayat peminjaman & pengembalian

### **Sync Data**
- Auto-sync data dari Firestore ke app lokal
- Fallback ke data lokal jika offline

---

## 🔌 Integration dengan Kode Existing

### Menggunakan Firebase Service:

```dart
import 'firebase_service.dart';

final firebaseService = FirebaseService();

// Login
final user = await firebaseService.login('username', 'password');

// Get books
final books = await firebaseService.getAllBooks();

// Sync ke DataRepository
await firebaseService.syncDataToRepository(DataRepository.instance);
```

---

## 🐛 Troubleshooting

| Error | Solusi |
|-------|--------|
| `PlatformException` | Pastikan `google-services.json` sudah di `android/app/` |
| `FlutterFirebaseCore not initialized` | Pastikan `Firebase.initializeApp()` di `main.dart` dipanggil sebelum `runApp()` |
| `apiKey` undefined di `firebase_options.dart` | Isi value placeholder dengan data dari Firebase Console |
| Build error Gradle | Jalankan `flutter clean` lalu `flutter pub get` |

---

## ✅ Verifikasi Setup Berhasil

Setelah semua langkah, Anda bisa verify dengan:

```dart
import 'firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Test koneksi
  final service = FirebaseService();
  final books = await service.getAllBooks();
  print('Connected! Books count: ${books.length}');
  
  runApp(const MyApp());
}
```

---

## 📚 Resources

- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Setup Guides](https://firebase.flutter.dev/docs/overview)
- [Firestore Best Practices](https://firebase.google.com/docs/firestore)

---

**Sudah selesai setup? 🎉**  
Sekarang Anda bisa mulai menggunakan Firebase untuk authenticate users dan manage data!
