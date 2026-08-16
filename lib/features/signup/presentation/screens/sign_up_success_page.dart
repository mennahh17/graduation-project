import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpSuccessPage extends StatelessWidget {
  const SignUpSuccessPage({super.key});

  Future<void> _goHome(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final name = (prefs.getString('${uid}_profile_full_name') ?? '').trim();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => MainNavigationScreen(userName: name)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ──────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E3B), kDarkGreen, kMedGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // ── Decorative plant elements ────────────────────────────────
          Positioned(top: -50, right: -50,
              child: Icon(Icons.eco_rounded, size: 220, color: Colors.white.withValues(alpha: 0.07))),
          Positioned(bottom: 40, left: -50,
              child: Icon(Icons.local_florist_rounded, size: 200, color: Colors.white.withValues(alpha: 0.06))),
          Positioned(top: 160, left: -30,
              child: Icon(Icons.grass_rounded, size: 140, color: Colors.white.withValues(alpha: 0.05))),
          Positioned(top: 80, right: 30,
              child: Icon(Icons.spa_rounded, size: 60, color: Colors.white.withValues(alpha: 0.12))),
          Positioned(bottom: 200, right: 20,
              child: Icon(Icons.nature_rounded, size: 50, color: Colors.white.withValues(alpha: 0.10))),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              child: Column(
                children: [
                  Spacer(),

                  // ── Success illustration ─────────────────────────────
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                        child: Icon(Icons.eco_rounded, size: 54, color: Colors.white),
                      ),
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF4CAF50),
                          ),
                          child: Icon(Icons.check_rounded, color: Colors.white, size: 26),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 36),

                  // ── Text ────────────────────────────────────────────
                  Text('Congratulations! 🎉',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                  SizedBox(height: 14),
                  Text(
                    'Your account has been created successfully!\nYour plant care journey begins now 🌱',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 16,
                      height: 1.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 12),

                  // ── Features chips ───────────────────────────────────
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _FeatureChip(icon: Icons.biotech_outlined, label: 'AI Diagnosis'),
                      _FeatureChip(icon: Icons.water_drop_outlined, label: 'Plant Tracking'),
                      _FeatureChip(icon: Icons.forum_outlined, label: 'Community'),
                      _FeatureChip(icon: Icons.wb_sunny_outlined, label: 'Weather Tips'),
                    ],
                  ),

                  Spacer(),

                  // ── CTA button ───────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _goHome(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).cardColor,
                        foregroundColor: kDarkGreen,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Let's Start! 🌿",
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          SizedBox(width: 6),
          Text(label, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
