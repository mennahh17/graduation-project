import 'package:flutter/material.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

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
                        '📩 Contact Us',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        "We're here to help! If you have questions, feedback, or suggestions about Seedling Care Companion, feel free to reach out to us.",
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '📧 Email Support',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'For general inquiries, technical support, or reporting issues:\n\n'
                        'Email: support@seedlingapp.com\n'
                        'Response Time: within 24–48 hours',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '💬 Community Support',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Need help using the app?\n\n'
                        '• Visit the in-app Help Center\n'
                        '• Check the FAQ section\n'
                        '• Ask questions inside the community discussion area',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '🛠 Report a Problem',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Please contact us if you experience:\n\n'
                        '• AI diagnosis errors\n'
                        '• App crashes or bugs\n'
                        '• Incorrect weather alerts\n'
                        '• Community misuse',
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      SizedBox(height: 25),

                      Text(
                        '🌍 Stay Connected',
                        style: TextStyle(
                          color: Color(0xFF88A63C),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Follow future updates and improvements as we continue enhancing the platform to make urban gardening smarter and more sustainable.',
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