import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message_model.dart';

class ChatService {
  final _db   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Get display name: SharedPreferences (UID-prefixed) → Firestore → email prefix → 'User'
  Future<String> get _myName async {
    final uid = _uid;
    final prefs = await SharedPreferences.getInstance();
    final prefix = uid != null ? '${uid}_' : '';
    final saved = prefs.getString('${prefix}profile_username') ??
        prefs.getString('${prefix}profile_full_name');
    if (saved != null && saved.trim().isNotEmpty) return saved.trim();

    if (uid != null) {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        final name = (doc.data() as Map)['full_name'] as String? ?? '';
        if (name.isNotEmpty) return name;
      }
    }

    return _auth.currentUser?.displayName ??
        _auth.currentUser?.email?.split('@').first ??
        'User';
  }

  String buildChatId({
    required String uid1,
    required String uid2,
    required String itemId,
  }) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}_$itemId';
  }

  Future<String> getOrCreateChat({
    required String itemId,
    required String itemName,
    required String otherUserId,
    required String otherUserName,
  }) async {
    final uid = _uid;
    if (uid == null) return '';

    final name   = await _myName;
    final chatId = buildChatId(uid1: uid, uid2: otherUserId, itemId: itemId);
    final docRef = _db.collection('chats').doc(chatId);
    final doc    = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'chat_id':           chatId,
        'item_id':           itemId,
        'item_name':         itemName,
        'participants':      [uid, otherUserId],
        'participant_names': {uid: name, otherUserId: otherUserName},
        'last_message':      '',
        'last_message_time': FieldValue.serverTimestamp(),
        'created_at':        FieldValue.serverTimestamp(),
      });
    }
    return chatId;
  }

  // ── Messages stream ──────────────────────────────────────────────────────
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    if (chatId.isEmpty) return Stream.value([]);
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sent_at', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MessageModel.fromJson(d.data())).toList());
  }

  // ── Chats list — NO orderBy (avoids composite index requirement) ─────────
  // Sorted in memory by last_message_time descending
  Stream<List<Map<String, dynamic>>> getUserChatsStream() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);

    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => d.data()).toList();
      // Sort in memory: newest first
      list.sort((a, b) {
        final ta = a['last_message_time'];
        final tb = b['last_message_time'];
        if (ta == null && tb == null) return 0;
        if (ta == null) return 1;
        if (tb == null) return -1;
        try {
          return (tb as Timestamp).compareTo(ta as Timestamp);
        } catch (_) {
          return 0;
        }
      });
      return list;
    });
  }

  // ── Send message ─────────────────────────────────────────────────────────
  Future<void> sendMessage({
    required String chatId,
    String text = '',
    String? imageUrl,
  }) async {
    final uid = _uid;
    if (uid == null || chatId.isEmpty) return;

    final name = await _myName;
    final id   = DateTime.now().millisecondsSinceEpoch.toString();

    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(id)
        .set({
      'id':          id,
      'sender_id':   uid,
      'sender_name': name,
      'text':        text,
      'image_url':   imageUrl,
      'type':        imageUrl != null ? 'image' : 'text',
      'reactions':   {},
      'sent_at':     FieldValue.serverTimestamp(),
      'read_by':     [uid],
    });

    await _db.collection('chats').doc(chatId).update({
      'last_message':      imageUrl != null ? '📷 Photo' : text,
      'last_message_time': FieldValue.serverTimestamp(),
    });
  }

  // ── Mark read ────────────────────────────────────────────────────────────
  Future<void> markRead(String chatId) async {
    final uid = _uid;
    if (uid == null) return;
    final snap = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sent_at', descending: true)
        .limit(20)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      final readBy = List<String>.from(doc.data()['read_by'] ?? []);
      if (!readBy.contains(uid)) {
        batch.update(doc.reference, {
          'read_by': FieldValue.arrayUnion([uid])
        });
      }
    }
    await batch.commit();
  }

  // ── Reactions ────────────────────────────────────────────────────────────
  Future<void> addReaction(String chatId, String msgId, String emoji) async {
    final uid = _uid;
    if (uid == null) return;
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(msgId)
        .update({'reactions.$uid': emoji});
  }

  Future<void> removeReaction(String chatId, String msgId) async {
    final uid = _uid;
    if (uid == null) return;
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(msgId)
        .update({'reactions.$uid': FieldValue.delete()});
  }

  // ── Delete message ───────────────────────────────────────────────────────
  Future<void> deleteMessage(String chatId, String msgId) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(msgId)
        .update({'text': '', 'deleted': true});
  }
}
