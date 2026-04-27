class PlantModel {
  final String id;
  final String name;
  final String description;
  final String imagePath;
  final DateTime plantedAt;
  final String notes;

  PlantModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.plantedAt,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imagePath': imagePath,
      'plantedAt': plantedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imagePath: json['imagePath'] ?? '',
      plantedAt: json['plantedAt'] == null
          ? DateTime.now()
          : DateTime.parse(json['plantedAt']),
      notes: json['notes'] ?? '',
    );
  }
}