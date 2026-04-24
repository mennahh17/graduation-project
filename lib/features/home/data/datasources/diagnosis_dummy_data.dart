import 'package:flutter/material.dart';
import '../models/diagnosis_history_item_model.dart';

class DiagnosisDummyData {
  static final ValueNotifier<List<DiagnosisHistoryItemModel>> diagnosesNotifier =
      ValueNotifier<List<DiagnosisHistoryItemModel>>([]);

  static List<DiagnosisHistoryItemModel> get diagnoses =>
      diagnosesNotifier.value;

  static void addDiagnosis(DiagnosisHistoryItemModel item) {
    final currentList =
        List<DiagnosisHistoryItemModel>.from(diagnosesNotifier.value);
    currentList.insert(0, item);
    diagnosesNotifier.value = currentList;
  }
}