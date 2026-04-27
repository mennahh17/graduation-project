import 'package:flutter/material.dart';

import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/home/data/datasources/plant_dummy_data.dart';
import 'features/home/data/datasources/diagnosis_dummy_data.dart';
import 'features/home/data/datasources/growth_tracking_dummy_data.dart'; // 👈 جديد

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PlantDummyData.loadPlants();
  await DiagnosisDummyData.loadDiagnoses();
  await GrowthTrackingDummyData.loadGrowthItems(); // 👈 جديد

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