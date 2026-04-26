import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firedisaster/pages/signInpage.dart';
import 'package:firedisaster/pages/startpage.dart';
import 'package:firedisaster/pages/homepage.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

// Import fire_detection_page.dart
import 'fire_detection_page.dart' as fire_page;

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    cameras = await availableCameras();
    fire_page.cameras = cameras; // Initialize cameras in fire_detection_page.dart
  } catch (e) {
    print("Init error: $e");
  }

  runApp(const MyApp());
}

// ─── App Root ─────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fire Disaster App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF4500),
          secondary: Color(0xFFFF8C00),
        ),
      ),

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              ),
            );
          }

          // ✅ USER LOGGED IN → Home Page
          if (snapshot.hasData) {
            return const Homepage(); // from pages/homepage.dart
          }

          // ❗ NOT LOGGED IN → Welcome/Login Page
          return const WelcomePage();
        },
      ),
    );
  }
}