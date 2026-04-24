import 'package:flutter/foundation.dart';

class CommunityPost {
  final String id;
  final String userName;
  final String? userImage;
  final String content;
  final String? postImage;
  final DateTime createdAt;
  int reactionsCount;
  int commentsCount;
  int sharesCount;
  bool isReacted;

  CommunityPost({
    required this.id,
    required this.userName,
    this.userImage,
    required this.content,
    this.postImage,
    required this.createdAt,
    this.reactionsCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isReacted = false,
  });
}

class CommunityPostsStore {
  CommunityPostsStore._();

  static final ValueNotifier<List<CommunityPost>> postsNotifier =
      ValueNotifier<List<CommunityPost>>([]);

  static void addPost(CommunityPost post) {
    final currentPosts = List<CommunityPost>.from(postsNotifier.value);
    currentPosts.insert(0, post);
    postsNotifier.value = currentPosts;
  }

  static void toggleReaction(String postId) {
    final currentPosts = List<CommunityPost>.from(postsNotifier.value);

    for (int i = 0; i < currentPosts.length; i++) {
      if (currentPosts[i].id == postId) {
        if (currentPosts[i].isReacted) {
          currentPosts[i].isReacted = false;
          if (currentPosts[i].reactionsCount > 0) {
            currentPosts[i].reactionsCount--;
          }
        } else {
          currentPosts[i].isReacted = true;
          currentPosts[i].reactionsCount++;
        }
        break;
      }
    }

    postsNotifier.value = currentPosts;
  }

  static void addComment(String postId) {
    final currentPosts = List<CommunityPost>.from(postsNotifier.value);

    for (int i = 0; i < currentPosts.length; i++) {
      if (currentPosts[i].id == postId) {
        currentPosts[i].commentsCount++;
        break;
      }
    }

    postsNotifier.value = currentPosts;
  }

  static void addShare(String postId) {
    final currentPosts = List<CommunityPost>.from(postsNotifier.value);

    for (int i = 0; i < currentPosts.length; i++) {
      if (currentPosts[i].id == postId) {
        currentPosts[i].sharesCount++;
        break;
      }
    }

    postsNotifier.value = currentPosts;
  }
}