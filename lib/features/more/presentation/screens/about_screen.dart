import 'package:flutter/material.dart';
import 'package:grad_project/features/more/presentation/screens/about_details_screen.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF97B647),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF97B647),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '🌱 About Seedling Care Companion',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF88A63C),
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Seedling Care Companion is an intelligent mobile application designed to support urban gardeners in nurturing healthy plants using artificial intelligence and smart technology.',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '🌿 Our Story',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF88A63C),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'This project was developed as a graduation project by students of the Faculty of Computer Science and Information Technology.\n\n'
                        'It was created to help urban gardeners overcome common plant care challenges such as plant diseases, improper care routines, and unpredictable weather conditions.',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '🎯 Our Mission',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF88A63C),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Our mission is to empower urban gardeners with:\n\n'
                        '• AI-powered plant diagnosis\n'
                        '• Weather-aware care recommendations\n'
                        '• Growth tracking and smart reminders\n'
                        '• A community-based exchange network\n\n'
                        'We aim to reduce plant loss, promote sustainable living, and encourage greener cities.',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: SizedBox(
                  width: 190,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AboutDetailsScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF97B647),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}