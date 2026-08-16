import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/community/data/services/community_post_service.dart';
import 'package:grad_project/features/community/data/services/user_service.dart';
import 'package:grad_project/features/home/data/models/community_post_model.dart';

class UserProfileScreen extends StatefulWidget {
  final UserModel user;
  const UserProfileScreen({super.key, required this.user});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _userService = UserService();
  final _postService = CommunityPostService();
  bool _isFollowing = false;
  bool _loadingFollow = false;
  int _followersCount = 0;

  @override
  void initState() {
    super.initState();
    _followersCount = widget.user.followers.length;
    _checkFollowing();
  }

  Future<void> _checkFollowing() async {
    final v = await _userService.isFollowing(widget.user.uid);
    if (mounted) setState(() => _isFollowing = v);
  }

  Future<void> _toggleFollow() async {
    setState(() => _loadingFollow = true);
    try {
      if (_isFollowing) {
        await _userService.unfollowUser(widget.user.uid);
        setState(() { _isFollowing = false; _followersCount--; });
      } else {
        await _userService.followUser(widget.user.uid);
        setState(() { _isFollowing = true; _followersCount++; });
      }
    } finally {
      if (mounted) setState(() => _loadingFollow = false);
    }
  }

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inDays > 0) return '${d.inDays}d ago';
    if (d.inHours > 0) return '${d.inHours}h ago';
    if (d.inMinutes > 0) return '${d.inMinutes}m ago';
    return 'just now';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 28),
              decoration: const BoxDecoration(
                gradient: kMainGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Stack(
                children: [
                  Positioned(right: -10, top: -5,
                      child: Icon(Icons.person_rounded, size: 100,
                          color: Colors.white.withValues(alpha: 0.08))),
                  Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        child: Text(widget.user.initials,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
                      ),
                      SizedBox(height: 14),
                      Text(widget.user.fullName,
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text(widget.user.email,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13)),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _StatBubble(value: '$_followersCount', label: 'Followers'),
                          SizedBox(width: 16),
                          _StatBubble(value: '${widget.user.following.length}', label: 'Following'),
                        ],
                      ),
                      SizedBox(height: 20),
                      GestureDetector(
                        onTap: _loadingFollow ? null : _toggleFollow,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                          decoration: BoxDecoration(
                            color: _isFollowing ? Colors.white.withValues(alpha: 0.2) : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: _loadingFollow
                              ? SizedBox(width: 18, height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Text(
                                  _isFollowing ? 'Following ✓' : 'Follow',
                                  style: TextStyle(
                                    color: _isFollowing ? Colors.white : kDarkGreen,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text('Posts 🌱',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
            ),
          ),

          StreamBuilder<List<CommunityPost>>(
            stream: _postService.getPostsStream(),
            builder: (context, snapshot) {
              final allPosts = snapshot.data ?? [];
              final posts = allPosts.where((p) => p.userName == widget.user.fullName).toList();

              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverToBoxAdapter(
                  child: Center(child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: kMedGreen),
                  )),
                );
              }

              if (posts.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.forum_outlined, size: 48, color: kMedGreen),
                        SizedBox(height: 12),
                        Text('No posts yet', style: TextStyle(color: context.appTextGrey, fontSize: 15)),
                      ],
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: kLightGreen,
                                child: Text(widget.user.initials,
                                    style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(posts[i].userName,
                                        style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 13)),
                                    Text(_timeAgo(posts[i].createdAt),
                                        style: TextStyle(color: context.appTextGrey, fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(posts[i].content,
                              style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.5)),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.favorite_border_rounded, size: 15, color: context.appTextGrey),
                              SizedBox(width: 4),
                              Text('${posts[i].reactionsCount}', style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                              SizedBox(width: 14),
                              Icon(Icons.mode_comment_outlined, size: 15, color: kMedGreen),
                              SizedBox(width: 4),
                              Text('${posts[i].commentsCount}', style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  childCount: posts.length,
                ),
              );
            },
          ),

          SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

class _StatBubble extends StatelessWidget {
  final String value;
  final String label;
  const _StatBubble({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
        ],
      ),
    );
  }
}
