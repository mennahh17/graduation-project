import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/app_notify.dart';
import 'package:grad_project/features/community/data/services/community_post_service.dart';
import 'package:grad_project/features/home/data/models/community_post_model.dart';
import 'package:grad_project/image_helper.dart';

class AddPostScreen extends StatefulWidget {
  final String userName;
  final bool isTab;

  const AddPostScreen({
    super.key,
    required this.userName,
    this.isTab = false,
  });

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _postController = TextEditingController();
  final _commentController = TextEditingController();
  final _postService = CommunityPostService();
  final _picker = ImagePicker();

  bool _isPosting = false;
  bool _showPostBox = false;
  File? _selectedImage;
  bool _uploadingImage = false;
  final Set<String> _selectedTags = {};
  String _searchQuery = '';
  String? _filterTag;

  static const _availableTags = [
    '#watering', '#disease', '#tips', '#growth',
    '#harvest', '#seedling', '#organic', '#question',
  ];

  static const _tagColors = {
    '#watering':  Color(0xFF3A9EDD),
    '#disease':   Color(0xFFE85A5A),
    '#tips':      Color(0xFF88A63C),
    '#growth':    Color(0xFF52B788),
    '#harvest':   Color(0xFFE8935A),
    '#seedling':  Color(0xFF2D6A4F),
    '#organic':   Color(0xFF7CB342),
    '#question':  Color(0xFF9B59B6),
  };

  @override
  void dispose() {
    _postController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (file != null && mounted) {
      setState(() => _selectedImage = File(file.path));
    }
  }

  Future<void> _submitPost() async {
    final text = _postController.text.trim();
    if (text.isEmpty && _selectedImage == null) return;
    setState(() => _isPosting = true);
    try {
      String? imageUrl;
      if (_selectedImage != null) {
        setState(() => _uploadingImage = true);
        imageUrl = await ImageHelper.uploadToCloudinary(_selectedImage!);
        setState(() => _uploadingImage = false);
      }
      await _postService.addPost(
        content: text,
        imageUrl: imageUrl,
        tags: _selectedTags.toList(),
      );
      _postController.clear();
      setState(() {
        _showPostBox = false;
        _selectedImage = null;
        _selectedTags.clear();
      });
      if (mounted) {
        AppNotify.success(context, 'Post shared with the community! 🌱',
            title: 'Posted!');
      }
    } catch (_) {
      if (mounted) AppNotify.error(context, 'Failed to share post', title: 'Error');
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  void _showCommentsSheet(CommunityPost post) {
    _commentController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            // ── Handle + title ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                children: [
                  Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10))),
                  SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.mode_comment_outlined, color: kMedGreen, size: 20),
                      SizedBox(width: 8),
                      Text('Comments',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                              color: ctx.appTextDark)),
                      Spacer(),
                      StreamBuilder<List<Map<String, dynamic>>>(
                        stream: _postService.getCommentsStream(post.id),
                        builder: (_, snap) {
                          final count = snap.data?.length ?? post.commentsCount;
                          return Text('$count',
                              style: TextStyle(color: kMedGreen, fontWeight: FontWeight.bold));
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Divider(color: ctx.appLightGreen, height: 1),
                ],
              ),
            ),
            // ── Comments list ─────────────────────────────────────────
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _postService.getCommentsStream(post.id),
                builder: (_, snap) {
                  final comments = snap.data ?? [];
                  if (comments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded,
                              color: kMedGreen, size: 40),
                          SizedBox(height: 10),
                          Text('No comments yet',
                              style: TextStyle(color: ctx.appTextGrey, fontSize: 14)),
                          SizedBox(height: 4),
                          Text('Be the first to comment!',
                              style: TextStyle(color: kMedGreen, fontSize: 12)),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    itemCount: comments.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final c = comments[i];
                      final name = (c['user_name'] as String?) ?? 'User';
                      final text = (c['text'] as String?) ?? '';
                      final initials = name.trim().isEmpty ? '?' :
                          name.trim().split(' ').length >= 2
                              ? '${name.trim().split(' ')[0][0]}${name.trim().split(' ')[1][0]}'.toUpperCase()
                              : name.trim()[0].toUpperCase();
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: kLightGreen,
                            child: Text(initials,
                                style: TextStyle(color: kDarkGreen,
                                    fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ctx.appLightGreen,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: TextStyle(fontWeight: FontWeight.bold,
                                          color: kDarkGreen, fontSize: 13)),
                                  SizedBox(height: 4),
                                  Text(text,
                                      style: TextStyle(color: ctx.appTextDark,
                                          fontSize: 13, height: 1.4)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            // ── Input box ─────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      maxLines: 3,
                      minLines: 1,
                      style: TextStyle(fontSize: 13, color: ctx.appTextDark),
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        hintStyle: TextStyle(color: ctx.appTextGrey, fontSize: 13),
                        filled: true,
                        fillColor: ctx.appLightGreen,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      if (_commentController.text.trim().isEmpty) return;
                      await _postService.addComment(post.id,
                          text: _commentController.text.trim());
                      _commentController.clear();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                          color: kDarkGreen, shape: BoxShape.circle),
                      child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inDays > 0) return '${d.inDays}d ago';
    if (d.inHours > 0) return '${d.inHours}h ago';
    if (d.inMinutes > 0) return '${d.inMinutes}m ago';
    return 'just now';
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ───────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -5,
                  child: Icon(Icons.forum_rounded,
                      size: 100,
                      color: Colors.white.withValues(alpha: 0.09)),
                ),
                Positioned(
                  left: -15,
                  bottom: -15,
                  child: Icon(Icons.eco_rounded,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.07)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!widget.isTab)
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.arrow_back_ios_new,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    if (!widget.isTab) SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Community 🌱',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        Spacer(),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _showPostBox = !_showPostBox),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _showPostBox
                                      ? Icons.close_rounded
                                      : Icons.add_rounded,
                                  color: kDarkGreen,
                                  size: 18,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  _showPostBox ? 'Cancel' : 'Post',
                                  style: TextStyle(
                                      color: kDarkGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text('Share your plant journey',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),

          // ── Search + filter bar ─────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                // Search field
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                    style: TextStyle(fontSize: 13, color: context.appTextDark),
                    decoration: InputDecoration(
                      hintText: 'Search posts...',
                      hintStyle: TextStyle(color: context.appTextGrey, fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded, color: kMedGreen, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                // Tag filter chips
                SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _filterTag == null,
                        color: kDarkGreen,
                        onTap: () => setState(() => _filterTag = null),
                      ),
                      ..._availableTags.map((tag) => _FilterChip(
                        label: tag,
                        selected: _filterTag == tag,
                        color: _tagColors[tag] ?? kMedGreen,
                        onTap: () => setState(() =>
                            _filterTag = _filterTag == tag ? null : tag),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Compose box ──────────────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOut,
            child: _showPostBox
                ? Container(
                    margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.07),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: kLightGreen,
                              child: Text(_initials(widget.userName),
                                  style: TextStyle(
                                      color: kDarkGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            SizedBox(width: 12),
                            Text(widget.userName,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: context.appTextDark,
                                    fontSize: 14)),
                          ],
                        ),
                        SizedBox(height: 12),
                        TextField(
                          controller: _postController,
                          maxLines: 4,
                          autofocus: true,
                          style: TextStyle(
                              fontSize: 14, color: context.appTextDark),
                          decoration: InputDecoration(
                            hintText:
                                "What's growing in your garden? 🌿",
                            hintStyle: TextStyle(
                                color: context.appTextGrey, fontSize: 13, height: 1.5),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        if (_selectedImage != null) ...[
                          SizedBox(height: 8),
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_selectedImage!,
                                    height: 140,
                                    width: double.infinity,
                                    fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 6,
                                right: 6,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedImage = null),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle),
                                    child: Icon(Icons.close_rounded,
                                        color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 10),
                        // ── Tag chips ────────────────────────────────
                        Text('Add tags:',
                            style: TextStyle(
                                color: context.appTextGrey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _availableTags.map((tag) {
                            final selected = _selectedTags.contains(tag);
                            final color = _tagColors[tag] ?? kMedGreen;
                            return GestureDetector(
                              onTap: () => setState(() {
                                if (selected) {
                                  _selectedTags.remove(tag);
                                } else {
                                  _selectedTags.add(tag);
                                }
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? color
                                      : color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: color.withOpacity(0.4)),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: selected ? Colors.white : color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 10),
                        const Divider(color: kLightGreen),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                    color: kLightGreen,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Icon(Icons.image_outlined,
                                    color: kDarkGreen, size: 18),
                              ),
                            ),
                            SizedBox(width: 6),
                            Text('Photo',
                                style: TextStyle(
                                    color: context.appTextGrey, fontSize: 12)),
                            Spacer(),
                            GestureDetector(
                              onTap: _isPosting ? null : _submitPost,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                    color: kDarkGreen,
                                    borderRadius:
                                        BorderRadius.circular(20)),
                                child: (_isPosting || _uploadingImage)
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white))
                                    : Text('Share',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Posts feed ────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<CommunityPost>>(
              stream: _postService.getPostsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    (snapshot.data ?? []).isEmpty) {
                  return Center(
                      child: CircularProgressIndicator(color: kMedGreen));
                }
                final allPosts = snapshot.data ?? [];
                // Apply search + tag filter
                final posts = allPosts.where((p) {
                  final matchesSearch = _searchQuery.isEmpty ||
                      p.content.toLowerCase().contains(_searchQuery) ||
                      p.userName.toLowerCase().contains(_searchQuery);
                  final matchesTag = _filterTag == null ||
                      p.tags.contains(_filterTag);
                  return matchesSearch && matchesTag;
                }).toList();
                if (posts.isEmpty && allPosts.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                            child: Icon(Icons.search_off_rounded, size: 40, color: kDarkGreen),
                          ),
                          SizedBox(height: 16),
                          Text('No matching posts', style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 16)),
                          SizedBox(height: 6),
                          Text('Try a different search or tag', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                }
                if (allPosts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: const BoxDecoration(
                                color: kLightGreen, shape: BoxShape.circle),
                            child: Icon(Icons.forum_outlined,
                                size: 48, color: kDarkGreen),
                          ),
                          SizedBox(height: 20),
                          Text('No posts yet',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: context.appTextDark)),
                          SizedBox(height: 8),
                          Text(
                              'Be the first to share your plant journey!',
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: context.appTextGrey, height: 1.5)),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                      16, 14, 16, _showPostBox ? 14 : 90),
                  itemCount: posts.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12),
                  itemBuilder: (_, i) => _PostCard(
                    post: posts[i],
                    timeAgo: _timeAgo(posts[i].createdAt),
                    initials: _initials(posts[i].userName),
                    tagColors: _tagColors,
                    onLike: () => _postService.toggleReaction(
                        posts[i].id, posts[i].isReacted),
                    onComment: () => _showCommentsSheet(posts[i]),
                    onShare: () => _postService.addShare(posts[i].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Post card with animated like ─────────────────────────────────────────────
class _PostCard extends StatefulWidget {
  final CommunityPost post;
  final String timeAgo;
  final String initials;
  final Map<String, Color> tagColors;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  const _PostCard({
    required this.post,
    required this.timeAgo,
    required this.initials,
    required this.tagColors,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _heartCtrl;
  late final Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 280));
    _heartScale = TweenSequence([
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.45)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 50),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.45, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 50),
    ]).animate(_heartCtrl);
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    super.dispose();
  }

  void _handleLike() {
    _heartCtrl.forward(from: 0);
    widget.onLike();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Author row ─────────────────────────────────────────────
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: kLightGreen,
                child: Text(widget.initials,
                    style: TextStyle(
                        color: kDarkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.post.userName,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: context.appTextDark,
                            fontSize: 14)),
                    Text(widget.timeAgo,
                        style:
                            TextStyle(color: context.appTextGrey, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: kLightGreen,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.eco_outlined, size: 12, color: kDarkGreen),
                    SizedBox(width: 4),
                    Text('Plant',
                        style: TextStyle(
                            color: kDarkGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),

          // ── Tags ──────────────────────────────────────────────────
          if (widget.post.tags.isNotEmpty) ...[
            SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: widget.post.tags.map((tag) {
                final color = widget.tagColors[tag] ?? kMedGreen;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withOpacity(0.35)),
                  ),
                  child: Text(tag,
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                );
              }).toList(),
            ),
          ],

          SizedBox(height: 10),

          // ── Content ────────────────────────────────────────────────
          if (widget.post.content.isNotEmpty)
            Text(widget.post.content,
                style: TextStyle(
                    color: context.appTextDark, fontSize: 14, height: 1.55)),

          // ── Post image ─────────────────────────────────────────────
          if (widget.post.postImageUrl != null) ...[
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                widget.post.postImageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : Container(
                        height: 200,
                        color: kLightGreen,
                        child: Center(
                            child: CircularProgressIndicator(
                                color: kMedGreen))),
                errorBuilder: (_, __, ___) => Container(
                    height: 80,
                    color: kLightGreen,
                    child: Center(
                        child: Icon(Icons.image_not_supported_outlined,
                            color: kMedGreen))),
              ),
            ),
          ],

          SizedBox(height: 14),
          Container(height: 1, color: kLightGreen),
          SizedBox(height: 10),

          // ── Actions ────────────────────────────────────────────────
          Row(
            children: [
              GestureDetector(
                onTap: _handleLike,
                child: ScaleTransition(
                  scale: _heartScale,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: (widget.post.isReacted
                              ? Colors.redAccent
                              : kTextGrey)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.post.isReacted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: widget.post.isReacted
                              ? Colors.redAccent
                              : kTextGrey,
                          size: 17,
                        ),
                        SizedBox(width: 5),
                        Text(
                          '${widget.post.reactionsCount}',
                          style: TextStyle(
                              color: widget.post.isReacted
                                  ? Colors.redAccent
                                  : kTextGrey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              _ActionBtn(
                icon: Icons.mode_comment_outlined,
                label: '${widget.post.commentsCount}',
                color: kMedGreen,
                onTap: widget.onComment,
              ),
              SizedBox(width: 8),
              _ActionBtn(
                icon: Icons.share_outlined,
                label: '${widget.post.sharesCount}',
                color: const Color(0xFF4A90D9),
                onTap: widget.onShare,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? color : color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Text(label,
              style: TextStyle(
                  color: selected ? Colors.white : color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
      );
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 17),
              SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
