import 'package:cloud_firestore/cloud_firestore.dart';

class GrowthTrackingItemModel {
  final String id;
  final String plantId;
  final String imagePath; // local path (temporary, not stored in Firestore)
  final String imageUrl;  // Cloudinary URL
  final String note;
  final DateTime createdAt;

  GrowthTrackingItemModel({
    required this.id,
    required this.plantId,
    this.imagePath = '',
    this.imageUrl = '',
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'plant_id': plantId,
    'image_url': imageUrl,
    'note': note,
    'created_at': createdAt.toIso8601String(),
  };

  factory GrowthTrackingItemModel.fromJson(Map<String, dynamic> json) =>
      GrowthTrackingItemModel(
        id: json['id'] ?? '',
        plantId: json['plant_id'] ?? '',
        imageUrl: json['image_url'] ?? '',
        note: json['note'] ?? '',
        createdAt: json['created_at'] == null
            ? DateTime.now()
            : json['created_at'] is Timestamp
                ? (json['created_at'] as Timestamp).toDate()
                : DateTime.parse(json['created_at']),
      );
}
