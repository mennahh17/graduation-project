import 'package:cloud_firestore/cloud_firestore.dart';

class DiagnosisHistoryItemModel {
  final String id;
  final String? plantId;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String imageUrl;   // ✅ من Cloudinary
  final String imagePath;  // للـ local fallback
  final DateTime diagnosedAt;
  final String status;
  final String note;

  const DiagnosisHistoryItemModel({
    required this.id,
    this.plantId,
    required this.plantName,
    required this.diseaseName,
    required this.confidence,
    this.imageUrl = '',
    this.imagePath = '',
    required this.diagnosedAt,
    required this.status,
    required this.note,
  });

  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(0)}%';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plant_id': plantId,
      'plant_name': plantName,
      'result_label': diseaseName,       // ✅ ERD: result_label
      'confidence_score': confidence,    // ✅ ERD: confidence_score
      'image_url': imageUrl,             // ✅ ERD: image_url
      'imagePath': imagePath,
      'diagnosis_date': diagnosedAt.toIso8601String(),
      'status': status,
      'recommendation': note,            // ✅ ERD: recommendation
    };
  }

  factory DiagnosisHistoryItemModel.fromJson(Map<String, dynamic> json) {
    return DiagnosisHistoryItemModel(
      id: json['id'] ?? '',
      plantId: json['plant_id'],
      plantName: json['plant_name'] ?? '',
      diseaseName: json['result_label'] ?? '',         // ✅ ERD: result_label
      confidence: (json['confidence_score'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] ?? '',               // ✅ ERD: image_url
      imagePath: json['imagePath'] ?? '',
      diagnosedAt: json['diagnosis_date'] == null
          ? DateTime.now()
          : json['diagnosis_date'] is Timestamp
              ? (json['diagnosis_date'] as Timestamp).toDate()
              : DateTime.parse(json['diagnosis_date']),
      status: json['status'] ?? '',
      note: json['recommendation'] ?? '',              // ✅ ERD: recommendation
    );
  }
}