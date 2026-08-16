import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/account/presentation/screens/account_screen.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_screen.dart';
import 'package:grad_project/features/home/presentation/screens/home_screen.dart';
import 'package:grad_project/features/home/presentation/screens/my_plants_screen.dart';
import 'package:grad_project/features/home/presentation/screens/add_post_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final String userName;
  const MainNavigationScreen({super.key, required this.userName});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(userName: widget.userName),
      const MyPlantsScreen(isTab: true),
      AddPlantScreen(),
      AddPostScreen(userName: widget.userName, isTab: true),
      AccountScreen(userName: widget.userName),
    ];
  }

  static final _navItems = [
    _NavItem(icon: Icons.home_rounded,          label: 'Home'),
    _NavItem(icon: Icons.local_florist_rounded,  label: 'Plants'),
    _NavItem(icon: Icons.biotech_outlined,       label: 'Diagnose'),
    _NavItem(icon: Icons.forum_rounded,          label: 'Community'),
    _NavItem(icon: Icons.person_rounded,         label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _ModernNavBar(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _ModernNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  const _ModernNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final isActive  = i == currentIndex;
            final item      = items[i];
            final isDiagnose = i == 2;

            if (isDiagnose) {
              return GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isActive
                        ? kMainGradient
                        : const LinearGradient(colors: [kMedGreen, kAccent]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: kDarkGreen.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, color: Colors.white, size: 20),
                      SizedBox(width: 6),
                      Text(item.label,
                          style: TextStyle(
                              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            }

            return GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(
                  horizontal: isActive ? 14 : 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? kDarkGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: isActive
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(item.label,
                              style: TextStyle(
                                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      )
                    : Icon(item.icon, color: const Color(0xFF9E9E9E), size: 24),
              ),
            );
          }),
        ),
      ),
    );
  }
}
