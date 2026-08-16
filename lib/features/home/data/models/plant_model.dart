import 'package:cloud_firestore/cloud_firestore.dart';

class PlantModel {
  final String id;
  final String name;
  final String description;
  final String imagePath;
  final String imageUrl;
  final DateTime plantedAt;
  final String notes;
  final String healthStatus;
  final DateTime? lastWatered;

  // ── New care fields ──────────────────────────────────────────────────────
  final int wateringFrequencyDays;   // how often to water (default 3)
  final String lightRequirement;    // Low / Medium / High
  final String room;                // Bedroom / Balcony / Living Room / etc.
  final double waterLevel;          // 0.0 – 1.0
  final double lightLevel;          // 0.0 – 1.0
  final DateTime? lastFertilized;
  final int fertilizerFrequencyDays; // default 14

  PlantModel({
    required this.id,
    required this.name,
    required this.description,
    this.imagePath = '',
    this.imageUrl = '',
    required this.plantedAt,
    required this.notes,
    this.healthStatus = 'Healthy',
    this.lastWatered,
    this.wateringFrequencyDays = 3,
    this.lightRequirement = 'Medium',
    this.room = 'Balcony',
    this.waterLevel = 0.5,
    this.lightLevel = 0.5,
    this.lastFertilized,
    this.fertilizerFrequencyDays = 14,
  });

  /// Days until next watering (negative = overdue)
  int get daysUntilWatering {
    if (lastWatered == null) return 0;
    final nextDate = lastWatered!.add(Duration(days: wateringFrequencyDays));
    return nextDate.difference(DateTime.now()).inDays;
  }

  bool get needsWater => daysUntilWatering <= 0;

  int get daysUntilFertilizing {
    if (lastFertilized == null) return 0;
    final nextDate = lastFertilized!.add(Duration(days: fertilizerFrequencyDays));
    return nextDate.difference(DateTime.now()).inDays;
  }

  bool get needsFertilizer => daysUntilFertilizing <= 0;

  /// 0–100 health score based on care adherence
  int get healthScore {
    int score = 100;
    // Watering penalty
    if (needsWater) {
      final overdue = daysUntilWatering.abs();
      score -= (overdue * 10).clamp(0, 40);
    }
    // Fertilizing penalty
    if (needsFertilizer) {
      final overdue = daysUntilFertilizing.abs();
      score -= (overdue * 5).clamp(0, 20);
    }
    // Disease penalty
    if (healthStatus.toLowerCase() != 'healthy') score -= 20;
    // Never went below 0
    return score.clamp(0, 100);
  }

  String get healthLabel {
    final s = healthScore;
    if (s >= 80) return 'Excellent';
    if (s >= 60) return 'Good';
    if (s >= 40) return 'Fair';
    return 'Needs Care';
  }

  /// Returns hex color value (use Color(plant.healthColorValue))
  int get healthColorValue {
    final s = healthScore;
    if (s >= 80) return 0xFF52B788;
    if (s >= 60) return 0xFF97B647;
    if (s >= 40) return 0xFFE8935A;
    return 0xFFE85A5A;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'plant_name': name,
    'description': description,
    'imagePath': imagePath,
    'image_url': imageUrl,
    'planting_date': plantedAt.toIso8601String(),
    'notes': notes,
    'health_status': healthStatus,
    'last_watered': lastWatered?.toIso8601String(),
    'watering_frequency_days': wateringFrequencyDays,
    'light_requirement': lightRequirement,
    'room': room,
    'water_level': waterLevel,
    'light_level': lightLevel,
    'last_fertilized': lastFertilized?.toIso8601String(),
    'fertilizer_frequency_days': fertilizerFrequencyDays,
  };

  factory PlantModel.fromJson(Map<String, dynamic> json) => PlantModel(
    id: json['id'] ?? '',
    name: json['plant_name'] ?? json['name'] ?? '',
    description: json['description'] ?? '',
    imagePath: json['imagePath'] ?? '',
    imageUrl: json['image_url'] ?? '',
    plantedAt: _parseDate(json['planting_date'] ?? json['plantedAt']),
    notes: json['notes'] ?? '',
    healthStatus: json['health_status'] ?? 'Healthy',
    lastWatered: json['last_watered'] != null
        ? _parseDate(json['last_watered'])
        : null,
    wateringFrequencyDays:
        (json['watering_frequency_days'] as num?)?.toInt() ?? 3,
    lightRequirement: json['light_requirement'] ?? 'Medium',
    room: json['room'] ?? 'Balcony',
    waterLevel: (json['water_level'] as num?)?.toDouble() ?? 0.5,
    lightLevel: (json['light_level'] as num?)?.toDouble() ?? 0.5,
    lastFertilized: json['last_fertilized'] != null
        ? _parseDate(json['last_fertilized'])
        : null,
    fertilizerFrequencyDays:
        (json['fertilizer_frequency_days'] as num?)?.toInt() ?? 14,
  );

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  PlantModel copyWith({
    String? healthStatus,
    DateTime? lastWatered,
    double? waterLevel,
    double? lightLevel,
    DateTime? lastFertilized,
  }) =>
      PlantModel(
        id: id,
        name: name,
        description: description,
        imagePath: imagePath,
        imageUrl: imageUrl,
        plantedAt: plantedAt,
        notes: notes,
        healthStatus: healthStatus ?? this.healthStatus,
        lastWatered: lastWatered ?? this.lastWatered,
        wateringFrequencyDays: wateringFrequencyDays,
        lightRequirement: lightRequirement,
        room: room,
        waterLevel: waterLevel ?? this.waterLevel,
        lightLevel: lightLevel ?? this.lightLevel,
        lastFertilized: lastFertilized ?? this.lastFertilized,
        fertilizerFrequencyDays: fertilizerFrequencyDays,
      );
}
