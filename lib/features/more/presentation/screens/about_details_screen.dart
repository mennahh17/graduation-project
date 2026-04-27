import 'package:flutter/material.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

class AboutDetailsScreen extends StatelessWidget {
  const AboutDetailsScreen({super.key});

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
                        '💡 What Makes Us Different',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Unlike traditional plant-care applications, our system focuses on giving users smart, simple, and practical support through AI and real-time environmental insights.\n\n'
                        'We integrate:\n'
                        '• Computer vision for early disease detection\n'
                        '• Weather-aware plant care recommendations\n'
                        '• Personalized suggestions based on plant needs\n'
                        '• A community-based seed and tool exchange network',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '👨‍💻 Our Team',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'This project was developed by a dedicated team of students passionate about mobile development, artificial intelligence, user experience, and sustainable gardening.\n\n'
                        'Together, we built Seedling Care Companion to make plant care easier, smarter, and more accessible for urban gardeners.',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '🌍 Our Vision',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'We believe technology can support sustainability. By combining artificial intelligence with everyday gardening practices, we hope to:\n\n'
                        '• Increase seedling survival rates\n'
                        '• Promote eco-friendly habits\n'
                        '• Strengthen local gardening communities\n'
                        '• Encourage smart, data-driven plant care',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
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