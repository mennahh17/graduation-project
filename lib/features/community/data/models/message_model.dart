import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final String? imageUrl;
  final String type; // 'text' | 'image'
  final Map<String, String> reactions;
  final List<String> readBy;
  final bool deleted;
  final DateTime sentAt;

  MessageModel({
    required this.id,
    required this.senderId,
    this.senderName = '',
    required this.text,
    this.imageUrl,
    this.type = 'text',
    this.reactions = const {},
    this.readBy = const [],
    this.deleted = false,
    required this.sentAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: json['id'] ?? '',
    senderId: json['sender_id'] ?? '',
    senderName: json['sender_name'] ?? '',
    text: json['text'] ?? '',
    imageUrl: json['image_url'],
    type: json['type'] ?? 'text',
    reactions: Map<String, String>.from(json['reactions'] ?? {}),
    readBy: List<String>.from(json['read_by'] ?? []),
    deleted: json['deleted'] ?? false,
    sentAt: json['sent_at'] == null
        ? DateTime.now()
        : json['sent_at'] is Timestamp
            ? (json['sent_at'] as Timestamp).toDate()
            : DateTime.now(),
  );
}
