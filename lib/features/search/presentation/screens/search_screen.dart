import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/account/presentation/screens/user_profile_screen.dart';
import 'package:grad_project/features/community/data/services/user_service.dart';

class SearchScreen extends StatefulWidget {
  final String userName;
  const SearchScreen({super.key, required this.userName});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  final _userService = UserService();
  List<UserModel> _results = [];
  final Map<String, bool> _followMap = {};
  bool _isSearching = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _isSearching = true);
    final results = await _userService.searchUsers(query);
    final Map<String, bool> follows = {};
    for (final u in results) {
      follows[u.uid] = await _userService.isFollowing(u.uid);
    }
    if (mounted) setState(() { _results = results; _followMap.addAll(follows); _isSearching = false; });
  }

  Future<void> _toggleFollow(UserModel user) async {
    final isFollowing = _followMap[user.uid] ?? false;
    setState(() => _followMap[user.uid] = !isFollowing);
    try {
      if (isFollowing) {
        await _userService.unfollowUser(user.uid);
      } else {
        await _userService.followUser(user.uid);
      }
    } catch (_) {
      if (mounted) setState(() => _followMap[user.uid] = isFollowing);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -5,
                    child: Icon(Icons.people_rounded, size: 100,
                        color: Colors.white.withValues(alpha: 0.09))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text('Find People 🌿',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 2),
                    Text('Search for plant lovers to follow',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                    SizedBox(height: 16),
                    // Search bar
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: _search,
                        style: TextStyle(color: context.appTextDark, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search by name...',
                          hintStyle: TextStyle(color: context.appTextGrey, fontSize: 14),
                          prefixIcon: Icon(Icons.search_rounded, color: kMedGreen, size: 22),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () { _searchCtrl.clear(); setState(() => _results = []); },
                                  child: Icon(Icons.close_rounded, color: context.appTextGrey, size: 20))
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────────────────────────
          Expanded(
            child: _isSearching
                ? Center(child: CircularProgressIndicator(color: kMedGreen))
                : _searchCtrl.text.isEmpty
                    ? _EmptySearchState()
                    : _results.isEmpty
                        ? _NoResultsState(query: _searchCtrl.text)
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _results.length,
                            separatorBuilder: (_, __) => SizedBox(height: 10),
                            itemBuilder: (_, i) => GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => UserProfileScreen(user: _results[i]),
                              )),
                              child: _UserCard(
                                user: _results[i],
                                isFollowing: _followMap[_results[i].uid] ?? false,
                                onToggleFollow: () => _toggleFollow(_results[i]),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
            child: Icon(Icons.person_search_rounded, size: 52, color: kDarkGreen),
          ),
          SizedBox(height: 20),
          Text('Search for plant lovers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
          SizedBox(height: 8),
          Text('Type a name to find and follow users', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
        ],
      ),
    );
  }
}

class _NoResultsState extends StatelessWidget {
  final String query;
  const _NoResultsState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: kMedGreen),
          SizedBox(height: 16),
          Text('No users found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
          SizedBox(height: 8),
          Text('No results for "$query"', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isFollowing;
  final VoidCallback onToggleFollow;
  const _UserCard({required this.user, required this.isFollowing, required this.onToggleFollow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: kLightGreen,
            child: Text(user.initials,
                style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName,
                    style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.people_outline_rounded, size: 13, color: context.appTextGrey),
                    SizedBox(width: 4),
                    Text('${user.followers.length} followers',
                        style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggleFollow,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isFollowing ? Colors.white : kDarkGreen,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isFollowing ? kMedGreen : kDarkGreen, width: 1.5),
              ),
              child: Text(
                isFollowing ? 'Following' : 'Follow',
                style: TextStyle(
                  color: isFollowing ? kDarkGreen : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
