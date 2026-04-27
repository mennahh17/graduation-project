import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/features/home/data/models/community_post_model.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_profile_screen.dart';
import 'package:grad_project/features/home/presentation/screens/add_post_screen.dart';
import 'package:grad_project/features/home/presentation/screens/diagnosis_history_screen.dart';
import 'package:grad_project/features/home/presentation/screens/my_plants_screen.dart';
import 'package:grad_project/features/home/presentation/widgets/custom_app_drawer.dart';
import 'package:grad_project/features/home/presentation/widgets/recent_diagnoses_section.dart';
import 'package:grad_project/features/home/presentation/widgets/smart_suggestions_section.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';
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
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedFullName = prefs.getString('profile_full_name');
    final savedUsername = prefs.getString('profile_username');

    if (!mounted) return;

    setState(() {
      if (savedUsername != null && savedUsername.trim().isNotEmpty) {
        displayName = savedUsername.trim();
      } else if (savedFullName != null && savedFullName.trim().isNotEmpty) {
        displayName = savedFullName.trim();
      } else {
        displayName = widget.userName;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      drawer: CustomAppDrawer(
        userName: displayName,
        currentRoute: 'home',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TopBar(),
              const SizedBox(height: 16),

              WelcomeCard(
                userName: displayName,
                onMyPlantsTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyPlantsScreen(),
                    ),
                  );
                },
                onAddPlantTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddPlantProfileScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),
              const WeatherCard(),

              const SizedBox(height: 26),
              SmartSuggestionsSection(
                onWeatherTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WeatherDetailsScreen(),
                    ),
                  );
                },
                onPlantHealthTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DiagnosisHistoryScreen(),
                    ),
                  );
                },
                onCareReminderTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyPlantsScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 26),
              const RecentDiagnosesSection(),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Community Posts',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF88A63C),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddPostScreen(
                            userName: displayName,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFF97B647),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              ValueListenableBuilder<List<CommunityPost>>(
                valueListenable: CommunityPostsStore.postsNotifier,
                builder: (context, posts, _) {
                  if (posts.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF97B647),
                          width: 1.2,
                        ),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 42,
                            color: Color(0xFF88A63C),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No posts yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Community posts will appear here after users start sharing their plant care experiences.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: posts.take(3).map((post) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _HomePostCard(post: post),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Builder(
          builder: (context) => InkWell(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.menu,
                size: 30,
                color: Color(0xFF88A63C),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(
              Icons.notifications_none_outlined,
              size: 30,
              color: Color(0xFF88A63C),
            ),
          ),
        ),
      ],
    );
  }
}

class WelcomeCard extends StatelessWidget {
  final String userName;
  final VoidCallback onMyPlantsTap;
  final VoidCallback onAddPlantTap;

  const WelcomeCard({
    super.key,
    required this.userName,
    required this.onMyPlantsTap,
    required this.onAddPlantTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF97B647),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  'Hi $userName!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'keep your plants happy & healthy today',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _WelcomeButton(
                      text: 'My plants',
                      onTap: onMyPlantsTap,
                    ),
                    const SizedBox(width: 12),
                    _WelcomeButton(
                      text: 'Add Plant',
                      onTap: onAddPlantTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: -4,
            right: 0,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8BAC3F),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: const Icon(
                Icons.person_outline,
                size: 54,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _WelcomeButton({
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF5EEDB),
          foregroundColor: const Color(0xFF88A63C),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _HomePostCard extends StatelessWidget {
  final CommunityPost post;

  const _HomePostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF97B647),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFF5EEDB),
                backgroundImage:
                    post.userImage != null ? AssetImage(post.userImage!) : null,
                child: post.userImage == null
                    ? const Icon(
                        Icons.person,
                        color: Color(0xFF6F8F2C),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  post.userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            post.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.favorite_border, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                '${post.reactionsCount}',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.comment_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                '${post.commentsCount}',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.share_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                '${post.sharesCount}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}