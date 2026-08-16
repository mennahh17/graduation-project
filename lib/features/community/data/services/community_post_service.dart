import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/features/home/data/models/community_post_model.dart';

class CommunityPostService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Get the user's display name from SharedPreferences (UID-prefixed) → Firestore
  Future<String> get _myName async {
    final uid = _uid;
    final prefs = await SharedPreferences.getInstance();
    final prefix = uid != null ? '${uid}_' : '';
    final saved = prefs.getString('${prefix}profile_username') ??
        prefs.getString('${prefix}profile_full_name');
    if (saved != null && saved.trim().isNotEmpty) return saved.trim();

    // Fallback: Firestore full_name
    if (uid != null) {
      try {
        final doc = await _firestore.collection('users').doc(uid).get();
        final name = (doc.data()?['full_name'] as String?) ?? '';
        if (name.isNotEmpty) return name;
      } catch (_) {}
    }

    return _auth.currentUser?.displayName ??
        _auth.currentUser?.email?.split('@').first ??
        'User';
  }

  Stream<List<CommunityPost>> getPostsStream() {
    return _firestore
        .collection('posts')
        .orderBy('created_at', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => CommunityPost.fromJson(doc.data())).toList());
  }

  Future<void> addPost({
    required String content,
    String? imageUrl,
    List<String> tags = const [],
  }) async {
    final uid = _uid;
    if (uid == null) return;

    final userName = await _myName;
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore.collection('posts').doc(id).set({
      'id': id,
      'user_id': uid,
      'user_name': userName,
      'user_image_url': null,
      'content': content,
      'post_image_url': imageUrl,
      'created_at': FieldValue.serverTimestamp(),
      'reactions_count': 0,
      'comments_count': 0,
      'shares_count': 0,
      'tags': tags,
    });
  }

  Future<void> toggleReaction(String postId, bool currentlyReacted) async {
    final uid = _uid;
    if (uid == null) return;
    final delta = currentlyReacted ? -1 : 1;
    await _firestore.collection('posts').doc(postId).update({
      'reactions_count': FieldValue.increment(delta),
    });
  }

  // Save actual comment text to subcollection + increment counter
  Future<void> addComment(String postId, {String text = ''}) async {
    final uid = _uid;
    if (uid == null) return;

    final userName = await _myName;
    final commentId = DateTime.now().millisecondsSinceEpoch.toString();

    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .set({
      'id': commentId,
      'user_id': uid,
      'user_name': userName,
      'text': text,
      'created_at': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('posts').doc(postId).update({
      'comments_count': FieldValue.increment(1),
    });
  }

  // Get comments stream for a post
  Stream<List<Map<String, dynamic>>> getCommentsStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('created_at', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  Future<void> addShare(String postId) async {
    await _firestore.collection('posts').doc(postId).update({
      'shares_count': FieldValue.increment(1),
    });
  }

  Future<void> deletePost(String postId) async {
    final uid = _uid;
    if (uid == null) return;
    // Only delete if owner
    final doc = await _firestore.collection('posts').doc(postId).get();
    if ((doc.data()?['user_id'] as String?) != uid) return;
    await _firestore.collection('posts').doc(postId).delete();
  }
}
