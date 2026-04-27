class DiagnosisHistoryItemModel {
  final String id;
  final String? plantId;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String imagePath;
  final DateTime diagnosedAt;
  final String status;
  final String note;

  const DiagnosisHistoryItemModel({
    required this.id,
    this.plantId,
    required this.plantName,
    required this.diseaseName,
    required this.confidence,
    required this.imagePath,
    required this.diagnosedAt,
    required this.status,
    required this.note,
  });

  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(0)}%';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'diseaseName': diseaseName,
      'confidence': confidence,
      'imagePath': imagePath,
      'diagnosedAt': diagnosedAt.toIso8601String(),
      'status': status,
      'note': note,
    };
  }

  factory DiagnosisHistoryItemModel.fromJson(Map<String, dynamic> json) {
    return DiagnosisHistoryItemModel(
      id: json['id'] ?? '',
      plantId: json['plantId'],
      plantName: json['plantName'] ?? '',
      diseaseName: json['diseaseName'] ?? '',
      confidence: (json['confidence'] as num).toDouble(),
      imagePath: json['imagePath'] ?? '',
      diagnosedAt: DateTime.parse(json['diagnosedAt']),
      status: json['status'] ?? '',
      note: json['note'] ?? '',
    );
  }
}