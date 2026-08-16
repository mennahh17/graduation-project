import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/features/auth/presentation/screens/sign_in_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _btnCtrl;
  late Animation<double> _btnScale;

  static const _slides = [
    _Slide(
      emoji: '🌿',
      title: 'Welcome to PlantX',
      subtitle: 'Your smart AI-powered plant care companion',
      description: 'Detect diseases, track growth, and care for your plants like never before.',
      color1: Color(0xFF2D6A4F),
      color2: Color(0xFF52B788),
    ),
    _Slide(
      emoji: '🔬',
      title: 'AI Disease Detection',
      subtitle: 'Instant & accurate diagnosis',
      description: 'Take a photo of any leaf and our AI will instantly identify diseases and recommend treatments.',
      color1: Color(0xFF1A5276),
      color2: Color(0xFF3A9EDD),
    ),
    _Slide(
      emoji: '💧',
      title: 'Smart Watering',
      subtitle: 'Never forget to water again',
      description: 'Set watering schedules, get reminders, and track the health of every plant in your garden.',
      color1: Color(0xFF1E8449),
      color2: Color(0xFF58D68D),
    ),
    _Slide(
      emoji: '🌱',
      title: 'Grow Together',
      subtitle: 'Join the plant community',
      description: 'Share tips, exchange seeds, and connect with fellow plant lovers around the world.',
      color1: Color(0xFF6C3483),
      color2: Color(0xFFAF7AC5),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _btnCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _btnScale = Tween<double>(begin: 1.0, end: 0.94).animate(
        CurvedAnimation(parent: _btnCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const SignInScreen(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ));
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [slide.color1, slide.color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Skip button ────────────────────────────────────────────
              if (_currentPage < _slides.length - 1)
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: _finish,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Skip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                )
              else
                SizedBox(height: 56),

              // ── PageView ───────────────────────────────────────────────
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _slides.length,
                  itemBuilder: (_, i) => _SlidePage(slide: _slides[i]),
                ),
              ),

              // ── Dots ───────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _currentPage ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              SizedBox(height: 32),

              // ── Next/Get Started button ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: GestureDetector(
                  onTapDown: (_) => _btnCtrl.forward(),
                  onTapUp: (_) { _btnCtrl.reverse(); _next(); },
                  onTapCancel: () => _btnCtrl.reverse(),
                  child: ScaleTransition(
                    scale: _btnScale,
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _slides.length - 1 ? 'Get Started' : 'Next',
                            style: TextStyle(
                              color: slide.color1,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            _currentPage == _slides.length - 1
                                ? Icons.rocket_launch_rounded
                                : Icons.arrow_forward_rounded,
                            color: slide.color1,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide {
  final String emoji;
  final String title;
  final String subtitle;
  final String description;
  final Color color1;
  final Color color2;
  const _Slide({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color1,
    required this.color2,
  });
}

class _SlidePage extends StatelessWidget {
  final _Slide slide;
  const _SlidePage({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Illustration ────────────────────────────────────────────
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
            child: Center(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
                child: Center(
                  child: Text(slide.emoji, style: TextStyle(fontSize: 80)),
                ),
              ),
            ),
          ),

          SizedBox(height: 40),

          // ── Title ────────────────────────────────────────────────────
          Text(slide.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2)),

          SizedBox(height: 12),

          Text(slide.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),

          SizedBox(height: 16),

          Text(slide.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 14,
                  height: 1.6)),
        ],
      ),
    );
  }
}
