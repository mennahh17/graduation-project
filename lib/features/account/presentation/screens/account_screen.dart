import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/home/data/services/plant_service.dart';
import 'package:grad_project/features/home/data/models/plant_model.dart';
import 'package:grad_project/features/home/presentation/screens/plant_details_screen.dart';
import 'package:grad_project/features/home/presentation/screens/diagnosis_history_screen.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:grad_project/features/more/presentation/screens/edit_profile_screen.dart';
import 'package:grad_project/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:grad_project/features/account/presentation/screens/followers_screen.dart';
import 'package:grad_project/features/account/presentation/screens/friends_screen.dart';
import 'package:grad_project/features/community/data/services/user_service.dart';
import 'package:grad_project/features/more/presentation/screens/about_screen.dart';
import 'package:grad_project/core/providers/theme_provider.dart';

class AccountScreen extends StatefulWidget {
  final String userName;
  const AccountScreen({super.key, required this.userName});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String displayName = '';
  String email = '';
  String? profileImagePath;
  final PlantService _plantService = PlantService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  String _key(String k) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return '${uid}_$k';
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;
    setState(() {
      displayName = prefs.getString(_key('profile_username')) ??
          prefs.getString(_key('profile_full_name')) ??
          widget.userName;
      email = user?.email ?? '';
      profileImagePath = prefs.getString(_key('profile_image_path'));
    });
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key('profile_image_path'), file.path);
      if (mounted) setState(() => profileImagePath = file.path);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await _showSignOutDialog();
    if (!confirmed || !mounted) return;
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  Future<bool> _showSignOutDialog() async {
    return await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Sign out',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: anim,
            child: Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 32),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: context.appCard,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: kDanger.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.logout_rounded,
                            color: kDanger, size: 32),
                      ),
                      const SizedBox(height: 18),
                      Text('Sign Out?',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: context.appTextDark)),
                      const SizedBox(height: 8),
                      Text(
                        'Are you sure you want to sign out\nof your account?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: context.appTextGrey,
                            fontSize: 14,
                            height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(ctx, false),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: context.appLightGreen,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text('Cancel',
                                      style: TextStyle(
                                          color: kDarkGreen,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(ctx, true),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: kDanger,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Text('Sign Out',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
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
            ),
          ),
        );
      },
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // ── Header with gradient ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                decoration: const BoxDecoration(
                  gradient: kMainGradient,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Profile', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            _HeaderIcon(icon: Icons.notifications_outlined,
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
                            SizedBox(width: 8),
                            _HeaderIcon(icon: Icons.edit_outlined,
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                                  _loadProfile();
                                }),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Avatar
                    GestureDetector(
                      onTap: _pickProfileImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            backgroundImage: profileImagePath != null
                                ? FileImage(File(profileImagePath!))
                                : null,
                            child: profileImagePath == null
                                ? Icon(Icons.person_rounded, size: 52, color: Colors.white)
                                : null,
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: Icon(Icons.camera_alt_rounded, size: 14, color: kDarkGreen),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(displayName,
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(email, style: TextStyle(color: Colors.white70, fontSize: 13)),
                    SizedBox(height: 18),
                    // Stats row
                    StreamBuilder<UserModel?>(
                      stream: UserService().getCurrentUserStream(),
                      builder: (context, userSnap) {
                        final userData = userSnap.data;
                        final followers = userData?.followers.length ?? 0;
                        final following = userData?.following.length ?? 0;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FollowersScreen())),
                              child: _StatItem(value: '$followers', label: 'Followers'),
                            ),
                            _divider(),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendsScreen())),
                              child: _StatItem(value: '$following', label: 'Following'),
                            ),
                            _divider(),
                            StreamBuilder<List<PlantModel>>(
                              stream: _plantService.getUserPlantsStream(),
                              builder: (_, snap) => _StatItem(value: '${(snap.data ?? []).length}', label: 'Plants'),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // ── My Plants quick grid ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Plants', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
                        TextButton(
                          onPressed: () {},
                          child: Text('See all', style: TextStyle(color: kMedGreen)),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    StreamBuilder<List<PlantModel>>(
                      stream: _plantService.getUserPlantsStream(),
                      builder: (context, snapshot) {
                        final plants = snapshot.data ?? [];
                        if (plants.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(18)),
                            child: Row(
                              children: [
                                Icon(Icons.local_florist_outlined, color: kMedGreen, size: 28),
                                SizedBox(width: 12),
                                Text('No plants yet', style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          );
                        }
                        return SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: plants.length,
                            itemBuilder: (_, i) => Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _MiniPlantCard(plant: plants[i]),
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 24),

                    // ── Menu options ───────────────────────────────────────
                    Text('Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
                    SizedBox(height: 12),
                    _MenuItem(icon: Icons.history_rounded, label: 'Diagnosis History', color: const Color(0xFFE8935A),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiagnosisHistoryScreen()))),
                    _MenuItem(icon: Icons.edit_outlined, label: 'Edit Profile', color: kMedGreen,
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                          _loadProfile();
                        }),
                    _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications', color: const Color(0xFF9B59B6),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
                    _MenuItem(icon: Icons.info_outline_rounded, label: 'About App', color: const Color(0xFF3A9EDD),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()))),
                    // Dark mode toggle
                    _DarkModeToggle(),
                    SizedBox(height: 8),
                    _MenuItem(icon: Icons.logout_rounded, label: 'Sign Out', color: kDanger,
                        onTap: _signOut, isDestructive: true),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

Widget _divider() => Container(width: 1, height: 30, color: Colors.white30);

class _MiniPlantCard extends StatelessWidget {
  final PlantModel plant;
  const _MiniPlantCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlantDetailsScreen(plant: plant))),
      child: Container(
        width: 90,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8)]),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: plant.imageUrl.isNotEmpty
                    ? CachedNetworkImage(imageUrl: plant.imageUrl, fit: BoxFit.cover, width: double.infinity,
                        errorWidget: (_, __, ___) => Container(color: kLightGreen,
                            child: Icon(Icons.local_florist_outlined, color: kMedGreen)))
                    : Container(color: kLightGreen,
                        child: Icon(Icons.local_florist_outlined, color: kMedGreen)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(plant.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.appTextDark)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDestructive ? const Color(0xFFFFF0F0) : context.appCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                color: isDestructive ? kDanger : context.appTextDark))),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isDestructive ? kDanger : Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _DarkModeToggle extends StatefulWidget {
  @override
  State<_DarkModeToggle> createState() => _DarkModeToggleState();
}

class _DarkModeToggleState extends State<_DarkModeToggle> {
  final _provider = ThemeProvider();

  @override
  void initState() {
    super.initState();
    _provider.addListener(() { if (mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3A3A5C).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _provider.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: const Color(0xFF3A3A5C),
              size: 18,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text('Dark Mode',
                style: TextStyle(fontWeight: FontWeight.w600, color: context.appTextDark, fontSize: 14)),
          ),
          Switch(
            value: _provider.isDark,
            onChanged: (_) => _provider.toggle(),
            activeColor: kDarkGreen,
          ),
        ],
      ),
    );
  }
}
