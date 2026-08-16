import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../models/growth_tracking_item_model.dart';

class GrowthTrackingService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final _cloudinary = CloudinaryPublic(
    'dt3xbaji1',
    'plantx_upload',
    cache: false,
  );

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<GrowthTrackingItemModel>> getGrowthUpdatesStream(String plantId) {
    final uid = _uid;
    if (uid == null) return Stream.value([]);

    // No compound query — filter client-side to avoid needing a composite index
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('growth_tracking')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => GrowthTrackingItemModel.fromJson(doc.data()))
            .where((item) => item.plantId == plantId)
            .toList());
  }

  Future<void> addGrowthUpdate({
    required String plantId,
    required File imageFile,
    required String note,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    String imageUrl = '';
    try {
      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'plantx/$uid/growth',
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      imageUrl = response.secureUrl;
    } catch (e) {
      // Image upload failed — save without image url, don't silently swallow
      throw Exception('Image upload failed: $e');
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('growth_tracking')
        .doc(id)
        .set({
      'id': id,
      'plant_id': plantId,
      'image_url': imageUrl,
      'note': note,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteGrowthUpdate(String id) async {
    final uid = _uid;
    if (uid == null) return;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('growth_tracking')
        .doc(id)
        .delete();
  }
}
