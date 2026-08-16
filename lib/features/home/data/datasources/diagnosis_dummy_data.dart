import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diagnosis_history_item_model.dart';

class DiagnosisDummyData {
  static const String _storageKey = 'diagnoses';

  static final ValueNotifier<List<DiagnosisHistoryItemModel>> diagnosesNotifier =
      ValueNotifier<List<DiagnosisHistoryItemModel>>([]);

  static List<DiagnosisHistoryItemModel> get diagnoses =>
      diagnosesNotifier.value;

  static Future<void> loadDiagnoses() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      diagnosesNotifier.value = [];
      return;
    }

    final List decoded = jsonDecode(savedData);
    diagnosesNotifier.value = decoded
        .map((item) => DiagnosisHistoryItemModel.fromJson(item))
        .toList();
  }

  static Future<void> addDiagnosis(DiagnosisHistoryItemModel item) async {
    final currentList =
        List<DiagnosisHistoryItemModel>.from(diagnosesNotifier.value);

    currentList.insert(0, item);
    diagnosesNotifier.value = currentList;

    await _saveDiagnoses(currentList);
  }

  static Future<void> _saveDiagnoses(
    List<DiagnosisHistoryItemModel> diagnoses,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      diagnoses.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }
}
