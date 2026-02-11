import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'data_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 Starting application...');

  // Initialize with local data immediately (no Firebase dependency)
  // Initialize with local data immediately so the app is usable offline/faster
  await DataRepository.instance.initializeWithLocalData();

  // Attempt to initialize Firebase and load Firestore data before starting the app.
  // If Firebase fails, the app will continue using local data.
  try {
    print(
      '📱 Attempting Firebase initialization with DefaultFirebaseOptions...',
    );
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully with DefaultFirebaseOptions');
  } catch (e) {
    print('⚠️  Initialization with DefaultFirebaseOptions failed: $e');
    try {
      print(
        '📱 Attempting Firebase.initializeApp() without options (use google-services.json)...',
      );
      await Firebase.initializeApp();
      print('✅ Firebase initialized successfully without explicit options');
    } catch (e2) {
      print(
        '⚠️  Firebase initialization failed entirely: $e2 (continuing with local data)',
      );
    }
  }

  // Try to load Firestore data if Firebase initialized
  try {
    await DataRepository.instance.initSampleData();
    print('✅ Firebase data loaded');
  } catch (e) {
    print('⚠️  Firebase data load failed: $e (continuing with local data)');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login Peminjaman Buku',
      home: const LoginPage(),
    );
  }
}
