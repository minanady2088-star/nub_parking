import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nub_barking/app_theme.dart';
import 'package:nub_barking/splash_screen.dart';
import 'package:nub_barking/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartParkingApp());
}

class SmartParkingApp extends StatelessWidget {
  const SmartParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NUB Parking',
      // Hiding the debug banner for a clean production look
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
