import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).viewPadding.top + 16, 24, 36),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D2E1C), kDarkGreen, kMedGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Stack(
                children: [
                  Positioned(right: -20, top: -20,
                      child: Icon(Icons.eco_rounded, size: 180, color: Colors.white.withValues(alpha: 0.07))),
                  Positioned(left: -30, bottom: -10,
                      child: Icon(Icons.local_florist_rounded, size: 150, color: Colors.white.withValues(alpha: 0.06))),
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
                      SizedBox(height: 20),
                      // App logo
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                        ),
                        child: Icon(Icons.eco_rounded, color: Colors.white, size: 50),
                      ),
                      SizedBox(height: 16),
                      Text('PlantX',
                          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      SizedBox(height: 6),
                      Text('Seedling Care Companion',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15)),
                      SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Text('Version 1.0.0',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),

                  // About section
                  _SectionCard(
                    icon: Icons.info_outline_rounded,
                    title: 'About the App',
                    child: Text(
                      'PlantX is an intelligent mobile application designed to help urban gardeners nurture healthy plants using artificial intelligence and smart technology.\n\n'
                      'Built as a graduation project by students of the Faculty of Computer Science and Information Technology.',
                      style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.6),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Features section
                  _SectionCard(
                    icon: Icons.star_outline_rounded,
                    title: 'Key Features',
                    child: Column(
                      children: const [
                        _FeatureRow(icon: Icons.biotech_outlined, color: Color(0xFF52B788),
                            title: 'AI Diagnosis', desc: 'Detect plant diseases from photos using TFLite models'),
                        _FeatureRow(icon: Icons.wb_sunny_outlined, color: Color(0xFFFFB547),
                            title: 'Weather Tips', desc: 'Real-time weather-based plant care recommendations'),
                        _FeatureRow(icon: Icons.water_drop_outlined, color: Color(0xFF3A9EDD),
                            title: 'Watering Reminders', desc: 'Smart reminders to keep your plants hydrated'),
                        _FeatureRow(icon: Icons.trending_up_rounded, color: Color(0xFF9B59B6),
                            title: 'Growth Tracking', desc: 'Track and document your plant\'s growth journey'),
                        _FeatureRow(icon: Icons.forum_outlined, color: Color(0xFFE8935A),
                            title: 'Community', desc: 'Share posts and exchange plants with other gardeners'),
                        _FeatureRow(icon: Icons.swap_horiz_rounded, color: Color(0xFF2D6A4F),
                            title: 'Exchange Market', desc: 'Trade seeds, tools, and plants with the community'),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Mission section
                  _SectionCard(
                    icon: Icons.flag_outlined,
                    title: 'Our Mission',
                    child: Text(
                      'We aim to reduce plant loss, promote sustainable urban living, and encourage greener cities by putting smart plant care in everyone\'s pocket.',
                      style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.6),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Team section
                  _SectionCard(
                    icon: Icons.people_outline_rounded,
                    title: 'Our Team',
                    child: Text(
                      'Developed by a dedicated team of computer science students passionate about mobile development, artificial intelligence, and sustainable living.\n\n'
                      'Faculty of Computer Science & Information Technology\nGraduation Project — 2025',
                      style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.6),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Tech stack
                  _SectionCard(
                    icon: Icons.code_rounded,
                    title: 'Built With',
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: const [
                        _TechChip(label: 'Flutter', icon: Icons.phone_android_rounded),
                        _TechChip(label: 'Firebase', icon: Icons.cloud_outlined),
                        _TechChip(label: 'TFLite AI', icon: Icons.psychology_outlined),
                        _TechChip(label: 'Cloudinary', icon: Icons.image_outlined),
                        _TechChip(label: 'OpenWeather', icon: Icons.wb_cloudy_outlined),
                        _TechChip(label: 'Firestore', icon: Icons.storage_outlined),
                      ],
                    ),
                  ),

                  SizedBox(height: 24),

                  // Footer
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.eco_rounded, color: kMedGreen, size: 32),
                        SizedBox(height: 8),
                        Text('Made with ❤️ for greener cities',
                            style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                        SizedBox(height: 4),
                        Text('© 2025 PlantX Team',
                            style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                      ],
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

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: kDarkGreen, size: 18),
              ),
              SizedBox(width: 12),
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark)),
            ],
          ),
          SizedBox(height: 14),
          const Divider(color: kLightGreen, height: 1),
          SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String desc;

  const _FeatureRow({required this.icon, required this.color, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 13)),
                SizedBox(height: 2),
                Text(desc, style: TextStyle(color: context.appTextGrey, fontSize: 12, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TechChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _TechChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kLightGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kMedGreen.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: kDarkGreen, size: 15),
          SizedBox(width: 6),
          Text(label, style: TextStyle(color: kDarkGreen, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
