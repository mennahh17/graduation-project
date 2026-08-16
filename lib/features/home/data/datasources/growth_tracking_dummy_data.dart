import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/growth_tracking_item_model.dart';

class GrowthTrackingDummyData {
  static const String _storageKey = 'growth_tracking';

  static final ValueNotifier<List<GrowthTrackingItemModel>>
      growthNotifier = ValueNotifier<List<GrowthTrackingItemModel>>([]);

  static List<GrowthTrackingItemModel> get items => growthNotifier.value;

  static Future<void> loadGrowthItems() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      growthNotifier.value = [];
      return;
    }

    final List decoded = jsonDecode(savedData);

    growthNotifier.value = decoded
        .map((item) => GrowthTrackingItemModel.fromJson(item))
        .toList();
  }

  static Future<void> addGrowthItem(GrowthTrackingItemModel item) async {
    final currentList =
        List<GrowthTrackingItemModel>.from(growthNotifier.value);

    currentList.insert(0, item);
    growthNotifier.value = currentList;

    await _saveGrowthItems(currentList);
  }

  static Future<void> deleteGrowthItem(String itemId) async {
    final currentList =
        growthNotifier.value.where((item) => item.id != itemId).toList();

    growthNotifier.value = currentList;

    await _saveGrowthItems(currentList);
  }

  static Future<void> _saveGrowthItems(
    List<GrowthTrackingItemModel> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      items.map((item) => item.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encoded);
  }
}
