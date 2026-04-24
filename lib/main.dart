import 'package:flutter/material.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() {
  runApp(const SeedlingApp());
}

class SeedlingApp extends StatelessWidget {
  const SeedlingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Seedling Care Companion',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5EEDB),
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}