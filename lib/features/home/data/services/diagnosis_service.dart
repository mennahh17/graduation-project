import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../models/diagnosis_history_item_model.dart';

class DiagnosisService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final _cloudinary = CloudinaryPublic(
    'dt3xbaji1',
    'plantx_upload',
    cache: false,
  );

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<DiagnosisHistoryItemModel>> getDiagnosesStream() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('diagnoses')
        .orderBy('diagnosis_date', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => DiagnosisHistoryItemModel.fromJson(doc.data()))
            .toList());
  }

  Future<void> saveDiagnosis({
    required String plantName,
    required String diseaseName,
    required double confidence,
    required String localImagePath,
    required String status,
    required String note,
    String? plantId,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    String imageUrl = '';

    try {
      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          localImagePath,
          folder: 'plantx/$uid/diagnoses',
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      imageUrl = response.secureUrl;
    } catch (e) {
      imageUrl = '';
    }

    final diagnosisId = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('diagnoses')
        .doc(diagnosisId)
        .set({
      'id': diagnosisId,
      'plant_id': plantId,
      'image_url': imageUrl,
      'result_label': diseaseName,
      'confidence_score': confidence,
      'recommendation': note,
      'diagnosis_date': FieldValue.serverTimestamp(),
      'plant_name': plantName,
      'status': status,
    });
  }
}