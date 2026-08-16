import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../models/plant_model.dart';
import 'streak_service.dart';

class PlantService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _cloudinary = CloudinaryPublic('dt3xbaji1', 'plantx_upload', cache: false);

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<PlantModel>> getUserPlantsStream() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('plants')
        .orderBy('planting_date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => PlantModel.fromJson(doc.data())).toList());
  }

  Future<void> addPlant({
    required String name,
    required String description,
    required String notes,
    String? localImagePath,
    String plantType = 'Seedling',
    int wateringFrequencyDays = 3,
    String lightRequirement = 'Medium',
    String room = 'Balcony',
  }) async {
    final uid = _uid;
    if (uid == null) return;

    String imageUrl = '';
    if (localImagePath != null) {
      try {
        final response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(localImagePath,
              folder: 'plantx/$uid',
              resourceType: CloudinaryResourceType.Image),
        );
        imageUrl = response.secureUrl;
      } catch (_) {}
    }

    final plantId = DateTime.now().millisecondsSinceEpoch.toString();
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('plants')
        .doc(plantId)
        .set({
      'id': plantId,
      'plant_name': name,
      'plant_type': plantType,
      'planting_date': FieldValue.serverTimestamp(),
      'health_status': 'Healthy',
      'last_watered': FieldValue.serverTimestamp(),
      'image_url': imageUrl,
      'description': description,
      'notes': notes.isEmpty ? 'No notes added yet.' : notes,
      'watering_frequency_days': wateringFrequencyDays,
      'light_requirement': lightRequirement,
      'room': room,
      'water_level': 0.6,
      'light_level': 0.5,
    });
  }

  Future<void> updateHealthStatus({required String plantId, required String healthStatus}) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).collection('plants').doc(plantId)
        .update({'health_status': healthStatus});
  }

  Future<void> waterPlant(String plantId) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).collection('plants').doc(plantId)
        .update({
      'last_watered': FieldValue.serverTimestamp(),
      'water_level': 1.0,
    });
    await StreakService().recordCareAction();
  }

  Future<void> fertilizePlant(String plantId) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).collection('plants').doc(plantId)
        .update({
      'last_fertilized': FieldValue.serverTimestamp(),
    });
    await StreakService().recordCareAction();
  }

  Future<void> updateLevels(String plantId, {double? waterLevel, double? lightLevel}) async {
    final uid = _uid;
    if (uid == null) return;
    final data = <String, dynamic>{};
    if (waterLevel != null) data['water_level'] = waterLevel;
    if (lightLevel != null) data['light_level'] = lightLevel;
    if (data.isNotEmpty) {
      await _firestore.collection('users').doc(uid).collection('plants').doc(plantId).update(data);
    }
  }

  Future<void> deletePlant(String plantId) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).collection('plants').doc(plantId).delete();
  }
}
