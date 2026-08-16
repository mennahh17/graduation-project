import 'package:cloud_firestore/cloud_firestore.dart';

class ExchangeItemModel {
  final String id;
  final String itemName;
  final String category;
  final String description;
  final String condition;
  final String ownerId;
  final String ownerName;
  final DateTime datePosted;
  final String? imagePath;   // local path (temporary)
  final String imageUrl;     // Cloudinary URL

  ExchangeItemModel({
    required this.id,
    required this.itemName,
    required this.category,
    required this.description,
    required this.condition,
    required this.ownerId,
    required this.ownerName,
    required this.datePosted,
    this.imagePath,
    this.imageUrl = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'item_name': itemName,
    'category': category,
    'description': description,
    'condition': condition,
    'owner_id': ownerId,
    'owner_name': ownerName,
    'date_posted': FieldValue.serverTimestamp(),
    'image_url': imageUrl,
  };

  factory ExchangeItemModel.fromJson(Map<String, dynamic> json) =>
      ExchangeItemModel(
        id: json['id'] ?? '',
        itemName: json['item_name'] ?? '',
        category: json['category'] ?? '',
        description: json['description'] ?? '',
        condition: json['condition'] ?? '',
        ownerId: json['owner_id'] ?? '',
        ownerName: json['owner_name'] ?? '',
        imageUrl: json['image_url'] ?? '',
        datePosted: json['date_posted'] == null
            ? DateTime.now()
            : json['date_posted'] is Timestamp
                ? (json['date_posted'] as Timestamp).toDate()
                : DateTime.parse(json['date_posted']),
      );
}
