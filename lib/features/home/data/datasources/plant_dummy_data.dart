import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plant_model.dart';

// ✅ الـ default plants اللي بتظهر للكل (assets فقط، مش Firebase)
class PlantDummyData {
  static const String _storageKey = 'user_plants';

  static final List<PlantModel> defaultPlants = [
    PlantModel(
      id: 'default_1',
      name: 'Strawberry plant',
      description:
          'Bright green leaves surround several ripe red strawberries. The plant appears healthy.',
      imagePath: 'assets/images/strawberry.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 20)),
      notes: 'Looks healthy and needs regular watering.',
    ),
    PlantModel(
      id: 'default_2',
      name: 'Aloe vera',
      description:
          'Aloe vera plant with thick green leaves. Well-maintained.',
      imagePath: 'assets/images/aloe_vera.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 35)),
      notes: 'Do not overwater. Keep in indirect sunlight.',
    ),
    PlantModel(
      id: 'default_3',
      name: 'Tomato plant',
      description:
          'Tomato plant with green leaves and red tomatoes. Fresh and productive.',
      imagePath: 'assets/images/tomato.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 15)),
      notes: 'Needs sunlight and support while growing.',
    ),
  ];

  // ✅ للـ ValueNotifier — بس للـ default plants مش اليوزر plants
  static final ValueNotifier<List<PlantModel>> plantsNotifier =
      ValueNotifier<List<PlantModel>>(defaultPlants);

  /// Load user-added plants from SharedPreferences
  static Future<void> loadPlants() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);
    if (savedData == null) return;

    final List decoded = jsonDecode(savedData);
    final userPlants = decoded.map((e) => PlantModel.fromJson(e)).toList();
    plantsNotifier.value = [...userPlants, ...defaultPlants];
  }

  /// Add a new plant and persist it
  static Future<void> addPlant(PlantModel plant) async {
    final current = List<PlantModel>.from(plantsNotifier.value)
        .where((p) => !p.id.startsWith('default_'))
        .toList();
    current.insert(0, plant);
    plantsNotifier.value = [...current, ...defaultPlants];
    await _savePlants(current);
  }

  /// Delete a plant by id
  static Future<void> deletePlant(String id) async {
    final current = List<PlantModel>.from(plantsNotifier.value)
        .where((p) => p.id != id && !p.id.startsWith('default_'))
        .toList();
    plantsNotifier.value = [...current, ...defaultPlants];
    await _savePlants(current);
  }

  static Future<void> _savePlants(List<PlantModel> plants) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(plants.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}