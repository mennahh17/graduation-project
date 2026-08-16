import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/community/data/services/community_post_service.dart';
import 'package:grad_project/features/home/data/models/community_post_model.dart';
import 'package:grad_project/features/home/data/models/plant_model.dart';
import 'package:grad_project/features/home/data/services/plant_service.dart';
import 'package:grad_project/features/home/data/services/streak_service.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_profile_screen.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_screen.dart';
import 'package:grad_project/features/home/presentation/screens/add_post_screen.dart';
import 'package:grad_project/features/home/presentation/screens/diagnosis_history_screen.dart';
import 'package:grad_project/features/home/presentation/screens/my_plants_screen.dart';
import 'package:grad_project/features/community/presentation/screens/chat_list_screen.dart';
import 'package:grad_project/features/community/presentation/screens/exchange_list_screen.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:grad_project/features/search/presentation/screens/search_screen.dart';
import 'package:grad_project/features/weather/presentation/screens/weather_details_screen.dart';
import 'package:grad_project/features/weather/presentation/widgets/weather_card.dart';


class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String displayName = '';

  @override
  void initState() {
    super.initState();
    displayName = widget.userName;
    _loadName();
  }

  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final name = prefs.getString('${uid}_profile_username') ??
        prefs.getString('${uid}_profile_full_name') ??
        widget.userName;
    if (mounted) setState(() => displayName = name.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // ── Subtle background decorations ───────────────────────────────
          Positioned(top: -40, right: -40,
              child: Icon(Icons.eco_rounded, size: 200,
                  color: kMedGreen.withOpacity(0.05))),
          Positioned(bottom: 200, left: -50,
              child: Icon(Icons.local_florist_rounded, size: 180,
                  color: kMedGreen.withOpacity(0.05))),
          Positioned(top: 300, right: -30,
              child: Icon(Icons.grass_rounded, size: 150,
                  color: kMedGreen.withOpacity(0.04))),
          SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Top bar ──────────────────────────────────────────────────
              _TopBar(displayName: displayName),
              SizedBox(height: 20),

              // ── Welcome banner ───────────────────────────────────────────
              _WelcomeBanner(
                userName: displayName,
                onMyPlants: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyPlantsScreen())),
                onAddPlant: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddPlantProfileScreen())),
                onDiagnose: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DiagnosisHistoryScreen())),
              ),
              SizedBox(height: 22),

              // ── Weather ──────────────────────────────────────────────────
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WeatherDetailsScreen())),
                child: const WeatherCard(),
              ),
              SizedBox(height: 22),

              // ── Today's tasks (plants needing water) ─────────────────────
              _TodayTasksSection(),
              SizedBox(height: 22),

              // ── Quick actions ─────────────────────────────────────────────
              _QuickActions(
                onDiagnose: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddPlantScreen())),
                onHistory: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DiagnosisHistoryScreen())),
                onMyPlants: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MyPlantsScreen())),
                onCommunity: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => AddPostScreen(userName: displayName))),
              ),
              SizedBox(height: 22),

              // ── Community posts ───────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Community',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextDark)),
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => AddPostScreen(userName: displayName))),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: kDarkGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('+ Post',
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 14),
              StreamBuilder<List<CommunityPost>>(
                stream: CommunityPostService().getPostsStream(),
                builder: (context, snapshot) {
                  final posts = snapshot.data ?? [];
                  if (posts.isEmpty) return _EmptyPostsCard();
                  return Column(
                    children: posts.take(3).map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PostCard(post: p),
                    )).toList(),
                  );
                },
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

void _showMenuSheet(BuildContext context, {String displayName = ''}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
          SizedBox(height: 20),
          Text('Menu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
          SizedBox(height: 16),
          _MenuTile(icon: Icons.search_rounded, label: 'Search Users', color: kMedGreen,
              onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen(userName: displayName))); }),
          _MenuTile(icon: Icons.history_rounded, label: 'Diagnosis History', color: kWarning,
              onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => DiagnosisHistoryScreen())); }),
          _MenuTile(icon: Icons.swap_horiz_rounded, label: 'Exchange Items', color: const Color(0xFF3A9EDD),
              onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const ExchangeListScreen())); }),
          _MenuTile(icon: Icons.chat_bubble_outline_rounded, label: 'Chats', color: const Color(0xFF9B59B6),
              onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatListScreen())); }),
        ],
      ),
    ),
  );
}

class _MenuTile extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20)),
      title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: context.appTextDark)),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}

// ── Top bar ──────────────────────────────────────────────────────────────────
class _TopBar extends StatefulWidget {
  final String displayName;
  const _TopBar({required this.displayName});

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    StreakService().getStreak().then((s) {
      if (mounted) setState(() => _streak = s);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showMenuSheet(context, displayName: widget.displayName),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.appCard,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
            ),
            child: Icon(Icons.menu_rounded, color: kDarkGreen, size: 24),
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good day, ${widget.displayName} 🌿',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark),
                  overflow: TextOverflow.ellipsis),
              Text('Let\'s care for your plants',
                  style: TextStyle(fontSize: 12, color: kMedGreen)),
            ],
          ),
        ),
        // ── Streak badge ─────────────────────────────────────────────
        if (_streak > 0) ...[
          GestureDetector(
            onTap: () => _showStreakDialog(context, _streak),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🔥', style: TextStyle(fontSize: 14)),
                  SizedBox(width: 4),
                  Text('$_streak',
                      style: TextStyle(
                          color: Color(0xFFFF6B35),
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ],
              ),
            ),
          ),
          SizedBox(width: 8),
        ],
        GestureDetector(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.appCard,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
            ),
            child: Icon(Icons.notifications_outlined, color: kDarkGreen, size: 24),
          ),
        ),
      ],
    );
  }

  void _showStreakDialog(BuildContext context, int streak) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🔥', style: TextStyle(fontSize: 48)),
            SizedBox(height: 8),
            Text('$streak Day Streak!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
            SizedBox(height: 8),
            Text(
              streak >= 7
                  ? 'Amazing! You\'ve been caring for your plants for $streak days in a row! 🌿'
                  : 'You\'ve cared for your plants $streak days in a row. Keep it up!',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.appTextGrey, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Keep it up! 💪', style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ── Welcome banner ────────────────────────────────────────────────────────────
class _WelcomeBanner extends StatelessWidget {
  final String userName;
  final VoidCallback onMyPlants;
  final VoidCallback onAddPlant;
  final VoidCallback onDiagnose;

  const _WelcomeBanner({
    required this.userName,
    required this.onMyPlants,
    required this.onAddPlant,
    required this.onDiagnose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kDarkGreen, kMedGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: kDarkGreen.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -15, top: -15,
              child: Icon(Icons.local_florist_rounded, size: 100,
                  color: Colors.white.withOpacity(0.10))),
          Positioned(left: -20, bottom: -20,
              child: Icon(Icons.grass_rounded, size: 90,
                  color: Colors.white.withOpacity(0.08))),
          Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.eco_rounded, color: Colors.white, size: 28),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, $userName!',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis),
                    Text('Your plants need you today 🌱',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _BannerButton(label: 'My Plants', icon: Icons.local_florist_outlined, onTap: onMyPlants)),
              SizedBox(width: 10),
              Expanded(child: _BannerButton(label: 'Add Plant', icon: Icons.add_circle_outline, onTap: onAddPlant)),
              SizedBox(width: 10),
              Expanded(child: _BannerButton(label: 'Diagnose', icon: Icons.biotech_outlined, onTap: onDiagnose)),
            ],
          ),
        ],
          ),
        ],
      ),
    );
  }
}

class _BannerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _BannerButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(label, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ── Today's tasks ─────────────────────────────────────────────────────────────
class _TodayTasksSection extends StatelessWidget {
  final PlantService _service = PlantService();

  _TodayTasksSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.task_alt_rounded, color: kDarkGreen, size: 18),
            ),
            SizedBox(width: 10),
            Text("Today's Tasks",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextDark)),
          ],
        ),
        SizedBox(height: 12),
        StreamBuilder<List<PlantModel>>(
          stream: _service.getUserPlantsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: kMedGreen),
              ));
            }

            final plants = snapshot.data ?? [];

            if (plants.isEmpty) {
              return _TaskCard(
                icon: Icons.add_circle_outline,
                iconColor: kMedGreen,
                bgColor: kLightGreen,
                title: 'Add your first plant',
                subtitle: 'Start tracking your plant care',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddPlantProfileScreen())),
              );
            }

            // Collect all tasks: water + fertilizer
            final List<Widget> taskWidgets = [];
            for (final plant in plants.take(5)) {
              if (plant.needsWater) {
                taskWidgets.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PlantTaskCard(
                    plant: plant,
                    type: _TaskType.water,
                    service: _service,
                  ),
                ));
              }
              if (plant.needsFertilizer) {
                taskWidgets.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PlantTaskCard(
                    plant: plant,
                    type: _TaskType.fertilize,
                    service: _service,
                  ),
                ));
              }
            }

            if (taskWidgets.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kLightGreen, kLightGreen.withValues(alpha: 0.5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: kMedGreen.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: Icon(Icons.check_circle_rounded, color: kDarkGreen, size: 28),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('All caught up! 🌿',
                              style: TextStyle(fontWeight: FontWeight.bold, color: kDarkGreen, fontSize: 15)),
                          SizedBox(height: 3),
                          Text('No watering or fertilizing tasks today',
                              style: TextStyle(color: kMedGreen, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(children: taskWidgets);
          },
        ),
      ],
    );
  }
}

enum _TaskType { water, fertilize }

class _PlantTaskCard extends StatefulWidget {
  final PlantModel plant;
  final _TaskType type;
  final PlantService service;
  const _PlantTaskCard({required this.plant, required this.type, required this.service});

  @override
  State<_PlantTaskCard> createState() => _PlantTaskCardState();
}

class _PlantTaskCardState extends State<_PlantTaskCard> with SingleTickerProviderStateMixin {
  bool _done = false;
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _scale = Tween<double>(begin: 1.0, end: 0.93)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _doAction() async {
    await _ctrl.forward();
    await _ctrl.reverse();
    setState(() => _done = true);
    if (widget.type == _TaskType.water) {
      await widget.service.waterPlant(widget.plant.id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${widget.plant.name} watered! 💧'),
        backgroundColor: const Color(0xFF3A9EDD), behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ));
    } else {
      await widget.service.fertilizePlant(widget.plant.id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${widget.plant.name} fertilized! 🌱'),
        backgroundColor: const Color(0xFF88A63C), behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWater = widget.type == _TaskType.water;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isWater ? kWater : kAccent;
    final bgCard = isDark
        ? context.appCard
        : (isWater ? const Color(0xFFE3F4FF) : const Color(0xFFF0F7E0));
    final label  = isWater ? 'Water' : 'Fertilize';
    final icon   = isWater ? Icons.water_drop_rounded : Icons.eco_rounded;
    final actionIcon = isWater ? Icons.water_drop_outlined : Icons.spa_outlined;

    return ScaleTransition(
      scale: _scale,
      child: AnimatedOpacity(
        opacity: _done ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
            boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: accent, size: 26),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.plant.name,
                        style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                    SizedBox(height: 2),
                    Text(
                      isWater
                          ? (widget.plant.daysUntilWatering < 0
                              ? 'Overdue by ${widget.plant.daysUntilWatering.abs()} day(s)!'
                              : 'Needs watering today')
                          : (widget.plant.daysUntilFertilizing < 0
                              ? 'Fertilizer overdue ${widget.plant.daysUntilFertilizing.abs()} day(s)!'
                              : 'Needs fertilizer today'),
                      style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _done ? null : _doAction,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _done ? Colors.grey.shade300 : accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(actionIcon, size: 14, color: _done ? Colors.grey : Colors.white),
                      SizedBox(width: 4),
                      Text(_done ? 'Done' : label,
                          style: TextStyle(
                            color: _done ? Colors.grey : Colors.white,
                            fontWeight: FontWeight.w600, fontSize: 13,
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _TaskCard({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: iconColor)),
                  Text(subtitle, style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final VoidCallback onDiagnose;
  final VoidCallback onHistory;
  final VoidCallback onMyPlants;
  final VoidCallback onCommunity;

  const _QuickActions({
    required this.onDiagnose,
    required this.onHistory,
    required this.onMyPlants,
    required this.onCommunity,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextDark)),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _ActionTile(icon: Icons.biotech_outlined, label: 'Diagnose', color: const Color(0xFF52B788), onTap: onDiagnose)),
            SizedBox(width: 10),
            Expanded(child: _ActionTile(icon: Icons.history_rounded, label: 'History', color: const Color(0xFFE8935A), onTap: onHistory)),
            SizedBox(width: 10),
            Expanded(child: _ActionTile(icon: Icons.local_florist_outlined, label: 'My Plants', color: const Color(0xFF4A90D9), onTap: onMyPlants)),
            SizedBox(width: 10),
            Expanded(child: _ActionTile(icon: Icons.forum_outlined, label: 'Community', color: kDarkGreen, onTap: onCommunity)),
          ],
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: context.appCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.appTextDark)),
          ],
        ),
      ),
    );
  }
}

// ── Community post card ───────────────────────────────────────────────────────
class _PostCard extends StatelessWidget {
  final CommunityPost post;
  const _PostCard({required this.post});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: kLightGreen,
                child: Icon(Icons.person_rounded, color: kDarkGreen, size: 20),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.userName, style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14)),
                    Text(_timeAgo(post.createdAt), style: TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(post.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.4)),
          SizedBox(height: 10),
          Row(
            children: [
              _PostStat(icon: Icons.favorite_border_rounded, count: post.reactionsCount, color: Colors.redAccent),
              SizedBox(width: 16),
              _PostStat(icon: Icons.chat_bubble_outline_rounded, count: post.commentsCount, color: kMedGreen),
              SizedBox(width: 16),
              _PostStat(icon: Icons.share_outlined, count: post.sharesCount, color: Colors.blueAccent),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostStat extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  const _PostStat({required this.icon, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        SizedBox(width: 4),
        Text('$count', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _EmptyPostsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLightGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.forum_outlined, color: kMedGreen, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No posts yet', style: TextStyle(fontWeight: FontWeight.bold, color: kDarkGreen)),
                Text('Be the first to share your plant journey!',
                    style: TextStyle(color: kMedGreen, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
