import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/community/data/services/user_service.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _userService = UserService();
  List<UserModel> _following = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _userService.getFollowing();
    if (mounted) setState(() { _following = list; _isLoading = false; });
  }

  Future<void> _unfollow(UserModel user) async {
    await _userService.unfollowUser(user.uid);
    setState(() => _following.remove(user));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  ),
                ),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Following', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('People you follow', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: kMedGreen))
                : _following.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                              child: Icon(Icons.group_outlined, size: 48, color: kDarkGreen),
                            ),
                            SizedBox(height: 20),
                            Text('Not following anyone', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextDark)),
                            SizedBox(height: 8),
                            Text('Search for plant lovers to follow',
                                textAlign: TextAlign.center, style: TextStyle(color: context.appTextGrey, height: 1.5)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _following.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10),
                        itemBuilder: (_, i) => _FollowingTile(
                          user: _following[i],
                          onUnfollow: () => _unfollow(_following[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FollowingTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onUnfollow;
  const _FollowingTile({required this.user, required this.onUnfollow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: kLightGreen,
            child: Text(user.initials, style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                Text(user.email, style: TextStyle(color: context.appTextGrey, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onUnfollow,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: kMedGreen),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('Unfollow', style: TextStyle(color: kDarkGreen, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
