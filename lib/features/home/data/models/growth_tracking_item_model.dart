class GrowthTrackingItemModel {
  final String id;
  final String plantId;
  final String imagePath;
  final String note;
  final DateTime createdAt;

  GrowthTrackingItemModel({
    required this.id,
    required this.plantId,
    required this.imagePath,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'imagePath': imagePath,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory GrowthTrackingItemModel.fromJson(Map<String, dynamic> json) {
    return GrowthTrackingItemModel(
      id: json['id'] ?? '',
      plantId: json['plantId'] ?? '',
      imagePath: json['imagePath'] ?? '',
      note: json['note'] ?? '',
      createdAt: json['createdAt'] == null
          ? DateTime.now()
          : DateTime.parse(json['createdAt']),
    );
  }
}