class DiagnosisResultModel {
  final String diagnosis;
  final double confidence;
  final String description;
  final List<String> recommendations;
  final String imagePath;
  final String plantName;
  final String note;

  DiagnosisResultModel({
    required this.diagnosis,
    required this.confidence,
    required this.description,
    required this.recommendations,
    required this.imagePath,
    required this.plantName,
    required this.note,
  });

  factory DiagnosisResultModel.fromJson(Map<String, dynamic> json) {
    return DiagnosisResultModel(
      diagnosis: json['diagnosis'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      recommendations: List<String>.from(json['recommendations'] ?? []),
      imagePath: json['imagePath'] ?? '',
      plantName: json['plantName'] ?? '',
      note: json['note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diagnosis': diagnosis,
      'confidence': confidence,
      'description': description,
      'recommendations': recommendations,
      'imagePath': imagePath,
      'plantName': plantName,
      'note': note,
    };
  }
}
