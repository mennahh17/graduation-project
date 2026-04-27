class ExchangeItemModel {
  final String id;
  final String itemName;
  final String category;
  final String description;
  final String condition;
  final String ownerName;
  final DateTime datePosted;
  final String? imagePath;

  ExchangeItemModel({
    required this.id,
    required this.itemName,
    required this.category,
    required this.description,
    required this.condition,
    required this.ownerName,
    required this.datePosted,
    this.imagePath,
  });
}