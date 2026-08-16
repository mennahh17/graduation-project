import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/providers/theme_provider.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/home/data/datasources/plant_dummy_data.dart';
import 'features/notifications/data/services/notification_service.dart';
import 'features/home/data/models/plant_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await PlantDummyData.loadPlants();
  await NotificationService().initialize();
  await ThemeProvider().load();
  _scheduleMorningSummary();

  runApp(const SeedlingApp());
}

Future<void> _scheduleMorningSummary() async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('plants')
        .get();
    final plants = snap.docs
        .map((d) => PlantModel.fromJson(d.data()))
        .toList();
    final water = plants.where((p) => p.needsWater).length;
    final fertilizer = plants.where((p) => p.needsFertilizer).length;
    await NotificationService().scheduleMorningSummary(
      plantsNeedingWater: water,
      plantsNeedingFertilizer: fertilizer,
    );
  } catch (_) {}
}

class SeedlingApp extends StatefulWidget {
  const SeedlingApp({super.key});

  @override
  State<SeedlingApp> createState() => _SeedlingAppState();
}

class _SeedlingAppState extends State<SeedlingApp> {
  final _themeProvider = ThemeProvider();

  @override
  void initState() {
    super.initState();
    _themeProvider.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Seedling Care Companion',
      theme: _themeProvider.lightTheme,
      darkTheme: _themeProvider.darkTheme,
      themeMode: _themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
