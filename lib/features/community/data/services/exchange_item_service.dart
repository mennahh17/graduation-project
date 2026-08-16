import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../models/exchange_item_model.dart';

class ExchangeItemService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final _cloudinary = CloudinaryPublic(
    'dt3xbaji1',
    'plantx_upload',
    cache: false,
  );

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<ExchangeItemModel>> getExchangeItemsStream() {
    return _firestore
        .collection('exchange_items')
        .orderBy('date_posted', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ExchangeItemModel.fromJson(doc.data()))
            .toList());
  }

  Future<void> addExchangeItem({
    required String itemName,
    required String category,
    required String description,
    required String condition,
    File? imageFile,
  }) async {
    final uid = _uid;
    final user = _auth.currentUser;
    if (uid == null || user == null) return;

    final ownerName = user.displayName ??
        user.email?.split('@').first ??
        'User';

    String imageUrl = '';
    if (imageFile != null) {
      try {
        final response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            imageFile.path,
            folder: 'plantx/$uid/exchange',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
        imageUrl = response.secureUrl;
      } catch (_) {}
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore.collection('exchange_items').doc(id).set({
      'id': id,
      'item_name': itemName,
      'category': category,
      'description': description,
      'condition': condition,
      'owner_id': uid,
      'owner_name': ownerName,
      'image_url': imageUrl,
      'date_posted': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteExchangeItem(String id) async {
    final uid = _uid;
    if (uid == null) return;
    // Only allow owner to delete
    final doc = await _firestore.collection('exchange_items').doc(id).get();
    if ((doc.data()?['owner_id'] as String?) != uid) return;
    await _firestore.collection('exchange_items').doc(id).delete();
  }

  Future<void> updateCondition(String id, String condition) async {
    final uid = _uid;
    if (uid == null) return;
    // Only allow owner to update
    final doc = await _firestore.collection('exchange_items').doc(id).get();
    if ((doc.data()?['owner_id'] as String?) != uid) return;
    await _firestore
        .collection('exchange_items')
        .doc(id)
        .update({'condition': condition});
  }
}
