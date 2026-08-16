import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CommunityPost {
  final String id;
  final String userId;
  final String userName;
  final String? userImageUrl;
  final String content;
  final String? postImageUrl;
  final DateTime createdAt;
  int reactionsCount;
  int commentsCount;
  int sharesCount;
  bool isReacted;
  final List<String> tags;

  CommunityPost({
    required this.id,
    required this.userId,
    required this.userName,
    this.userImageUrl,
    required this.content,
    this.postImageUrl,
    required this.createdAt,
    this.reactionsCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isReacted = false,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'user_name': userName,
    'user_image_url': userImageUrl,
    'content': content,
    'post_image_url': postImageUrl,
    'created_at': FieldValue.serverTimestamp(),
    'reactions_count': reactionsCount,
    'comments_count': commentsCount,
    'shares_count': sharesCount,
    'tags': tags,
  };

  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
    id: json['id'] ?? '',
    userId: json['user_id'] ?? '',
    userName: json['user_name'] ?? '',
    userImageUrl: json['user_image_url'],
    content: json['content'] ?? '',
    postImageUrl: json['post_image_url'],
    createdAt: json['created_at'] == null
        ? DateTime.now()
        : json['created_at'] is Timestamp
            ? (json['created_at'] as Timestamp).toDate()
            : DateTime.parse(json['created_at']),
    reactionsCount: (json['reactions_count'] as num?)?.toInt() ?? 0,
    commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
    sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
    tags: List<String>.from(json['tags'] ?? []),
  );
}

class CommunityPostsStore {
  CommunityPostsStore._();

  static final ValueNotifier<List<CommunityPost>> postsNotifier =
      ValueNotifier<List<CommunityPost>>([]);

  static void setAll(List<CommunityPost> posts) {
    postsNotifier.value = posts;
  }

  static void toggleReaction(String postId) {
    final currentPosts = List<CommunityPost>.from(postsNotifier.value);
    for (int i = 0; i < currentPosts.length; i++) {
      if (currentPosts[i].id == postId) {
        if (currentPosts[i].isReacted) {
          currentPosts[i].isReacted = false;
          if (currentPosts[i].reactionsCount > 0) currentPosts[i].reactionsCount--;
        } else {
          currentPosts[i].isReacted = true;
          currentPosts[i].reactionsCount++;
        }
        break;
      }
    }
    postsNotifier.value = currentPosts;
  }
}
