import 'package:flutter/material.dart';
import 'package:grad_project/features/account/presentation/screens/account_screen.dart';
import 'package:grad_project/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:grad_project/features/community/presentation/screens/chat_list_screen.dart';
import 'package:grad_project/features/community/presentation/screens/exchange_list_screen.dart';
import 'package:grad_project/features/home/presentation/screens/main_navigation_screen.dart';
import 'package:grad_project/features/search/presentation/screens/search_screen.dart';
import 'package:grad_project/features/more/presentation/screens/edit_profile_screen.dart';
import 'package:grad_project/features/more/presentation/screens/about_screen.dart';
import 'package:grad_project/features/more/presentation/screens/contact_us_screen.dart';

class CustomAppDrawer extends StatelessWidget {
  final String userName;
  final String currentRoute;
  final VoidCallback? onProfileUpdated;

  const CustomAppDrawer({
    super.key,
    required this.userName,
    required this.currentRoute,
    this.onProfileUpdated,
  });

  void _goToPage(BuildContext context, String route) {
    Navigator.pop(context);

    if (route == currentRoute) return;

    if (route == 'home') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainNavigationScreen(userName: userName),
        ),
      );
    } else if (route == 'search') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SearchScreen(userName: userName),
        ),
      );
    } else if (route == 'account') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AccountScreen(userName: userName),
        ),
      );
    } else if (route == 'exchange') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ExchangeListScreen(),
        ),
      );
    } else if (route == 'chats') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ChatListScreen(),
        ),
      );
    }
  }

  void _openAbout(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AboutScreen(),
      ),
    );
  }

  void _openContactUs(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ContactUsScreen(),
      ),
    );
  }

  void _openEditProfile(BuildContext context) async {
    Navigator.pop(context);
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (updated == true) {
      onProfileUpdated?.call();
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF5EEDB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Logout',
            style: TextStyle(
              color: Color(0xFF88A63C),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to log out?',
            style: TextStyle(
              color: Color(0xFF6F8F2C),
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                'No',
                style: TextStyle(
                  color: Color(0xFF88A63C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SignInScreen(),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF97B647),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.72,
      backgroundColor: const Color(0xFF97B647),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              SizedBox(height: 10),

              DrawerMenuButton(
                text: 'Home',
                onTap: () => _goToPage(context, 'home'),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Search',
                onTap: () => _goToPage(context, 'search'),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Account',
                onTap: () => _goToPage(context, 'account'),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Exchange',
                onTap: () => _goToPage(context, 'exchange'),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Chats',
                onTap: () => _goToPage(context, 'chats'),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'About',
                onTap: () => _openAbout(context),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Contact us',
                onTap: () => _openContactUs(context),
              ),
              SizedBox(height: 14),

              DrawerMenuButton(
                text: 'Edit Profile',
                onTap: () => _openEditProfile(context),
              ),

              Spacer(),

              SizedBox(
                width: 170,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                  icon: Icon(Icons.logout, size: 18),
                  label: Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5EEDB),
                    foregroundColor: const Color(0xFF88A63C),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawerMenuButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const DrawerMenuButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 42,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF5EEDB),
          foregroundColor: const Color(0xFF88A63C),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
