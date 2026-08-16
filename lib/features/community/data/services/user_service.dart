import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final List<String> followers;
  final List<String> following;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.followers = const [],
    this.following = const [],
  });

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      fullName: d['full_name'] ?? '',
      email: d['email'] ?? '',
      followers: List<String>.from(d['followers'] ?? []),
      following: List<String>.from(d['following'] ?? []),
    );
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}

class UserService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get currentUid => _auth.currentUser?.uid;

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    try {
      final snap = await _db.collection('users').get();
      return snap.docs
          .map(UserModel.fromDoc)
          .where((u) =>
              u.uid != currentUid &&
              (u.fullName.toLowerCase().contains(q) ||
               u.email.toLowerCase().contains(q)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> isFollowing(String targetUid) async {
    if (currentUid == null) return false;
    final doc = await _db.collection('users').doc(currentUid).get();
    final data = doc.data() as Map<String, dynamic>?;
    final following = List<String>.from(data?['following'] ?? []);
    return following.contains(targetUid);
  }

  Future<void> followUser(String targetUid) async {
    final uid = currentUid;
    if (uid == null) return;
    final batch = _db.batch();
    // set(merge:true) creates the field if it doesn't exist — safe for old users
    batch.set(
      _db.collection('users').doc(uid),
      {'following': FieldValue.arrayUnion([targetUid])},
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection('users').doc(targetUid),
      {'followers': FieldValue.arrayUnion([uid])},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> unfollowUser(String targetUid) async {
    final uid = currentUid;
    if (uid == null) return;
    final batch = _db.batch();
    batch.set(
      _db.collection('users').doc(uid),
      {'following': FieldValue.arrayRemove([targetUid])},
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection('users').doc(targetUid),
      {'followers': FieldValue.arrayRemove([uid])},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Stream<UserModel?> getCurrentUserStream() {
    final uid = currentUid;
    if (uid == null) return const Stream.empty();
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromDoc(doc);
    });
  }

  Future<List<UserModel>> getFollowers() async {
    final uid = currentUid;
    if (uid == null) return [];
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data() as Map<String, dynamic>?;
    final followerIds = List<String>.from(data?['followers'] ?? []);
    if (followerIds.isEmpty) return [];
    final snap = await _db.collection('users').where(FieldPath.documentId, whereIn: followerIds).get();
    return snap.docs.map(UserModel.fromDoc).toList();
  }

  Future<List<UserModel>> getFollowing() async {
    final uid = currentUid;
    if (uid == null) return [];
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data() as Map<String, dynamic>?;
    final followingIds = List<String>.from(data?['following'] ?? []);
    if (followingIds.isEmpty) return [];
    final snap = await _db.collection('users').where(FieldPath.documentId, whereIn: followingIds).get();
    return snap.docs.map(UserModel.fromDoc).toList();
  }
}
