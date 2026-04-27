import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/plant_model.dart';

class PlantDummyData {
  static const String _storageKey = 'plants';

  static final List<PlantModel> _defaultPlants = [
    PlantModel(
      id: '1',
      name: 'Strawberry plant',
      description:
          'Bright green leaves surround several ripe red strawberries and some unripe green ones. The plant appears healthy and is placed outdoors in a garden setting.',
      imagePath: 'assets/images/strawberry.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 20)),
      notes: 'Looks healthy and needs regular watering.',
    ),
    PlantModel(
      id: '2',
      name: 'Aloe vera',
      description:
          'Aloe vera plant with thick green leaves. It looks healthy and well-maintained.',
      imagePath: 'assets/images/aloe_vera.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 35)),
      notes: 'Do not overwater. Keep in indirect sunlight.',
    ),
    PlantModel(
      id: '3',
      name: 'Tomato plant',
      description:
          'Tomato plant with green leaves and red tomatoes. The plant appears fresh and productive.',
      imagePath: 'assets/images/tomato.png',
      plantedAt: DateTime.now().subtract(const Duration(days: 15)),
      notes: 'Needs sunlight and support while growing.',
    ),
  ];

  static final ValueNotifier<List<PlantModel>> plantsNotifier =
      ValueNotifier<List<PlantModel>>([]);

  static List<PlantModel> get plants => plantsNotifier.value;

  static Future<void> loadPlants() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      plantsNotifier.value = List<PlantModel>.from(_defaultPlants);
      await _savePlants(plantsNotifier.value);
      return;
    }

    final List decoded = jsonDecode(savedData);
    plantsNotifier.value =
        decoded.map((item) => PlantModel.fromJson(item)).toList();
  }

  static Future<void> addPlant(PlantModel plant) async {
    final currentList = List<PlantModel>.from(plantsNotifier.value);
    currentList.insert(0, plant);

    plantsNotifier.value = currentList;
    await _savePlants(currentList);
  }

  static Future<void> deletePlant(String plantId) async {
    final currentList = plantsNotifier.value
        .where((plant) => plant.id != plantId)
        .toList();

    plantsNotifier.value = currentList;
    await _savePlants(currentList);
  }

  static Future<void> _savePlants(List<PlantModel> plants) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      plants.map((plant) => plant.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encoded);
  }
}