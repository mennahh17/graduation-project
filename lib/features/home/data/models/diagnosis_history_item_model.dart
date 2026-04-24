class DiagnosisHistoryItemModel {
  final String id;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String imagePath;
  final DateTime diagnosedAt;
  final String status;
  final String note;

  const DiagnosisHistoryItemModel({
    required this.id,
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
}