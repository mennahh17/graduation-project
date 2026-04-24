import 'package:flutter/material.dart';

void main() {
  runApp(const SeedlingCareApp());
}

class SeedlingCareApp extends StatelessWidget {
  const SeedlingCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Seedling Care Companion',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5EEDB),
      ),
      home: const HomeScreen(userName: 'FELO'),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final String userName;

  const HomeScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> diagnoses = [];
    final List<Map<String, String>> posts = [];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TopBar(),
              const SizedBox(height: 16),
              WelcomeCard(userName: userName),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Diagnoses',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF88A63C),
                    ),
                  ),
                  if (diagnoses.isNotEmpty)
                    const Text(
                      'view all →',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF88A63C),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              diagnoses.isEmpty
                  ? Container(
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
                            Icons.search_off,
                            size: 42,
                            color: Color(0xFF88A63C),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No diagnoses yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Scan your plant to detect diseases and see results here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                        ],
                      ),
                    )
                  : SizedBox(
                      height: 250,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: diagnoses.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = diagnoses[index];
                          return DiagnosisCard(
                            plant: item['plant']!,
                            issue: item['issue']!,
                            confidence: item['confidence']!,
                            treatment: item['treatment']!,
                          );
                        },
                      ),
                    ),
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
                  Container(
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
                ],
              ),
              const SizedBox(height: 16),
              posts.isEmpty
                  ? Container(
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
                    )
                  : const SizedBox(),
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
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(
          Icons.menu,
          size: 30,
          color: Color(0xFF88A63C),
        ),
        Icon(
          Icons.notifications_none_outlined,
          size: 30,
          color: Color(0xFF88A63C),
        ),
      ],
    );
  }
}

class WelcomeCard extends StatelessWidget {
  final String userName;

  const WelcomeCard({super.key, required this.userName});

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
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: const [
                    ActionBtn(text: 'My plants'),
                    ActionBtn(text: 'Add Plant'),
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

class ActionBtn extends StatelessWidget {
  final String text;

  const ActionBtn({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFF5EEDB),
        foregroundColor: const Color(0xFF88A63C),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class DiagnosisCard extends StatelessWidget {
  final String plant;
  final String issue;
  final String confidence;
  final String treatment;

  const DiagnosisCard({
    super.key,
    required this.plant,
    required this.issue,
    required this.confidence,
    required this.treatment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EEDB),
        border: Border.all(color: const Color(0xFF97B647), width: 1.2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFD9E3B8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_florist,
              size: 40,
              color: Color(0xFF6F8F2C),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Plant: $plant',
            style: const TextStyle(
              color: Color(0xFF6F8F2C),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Detected Issue: $issue',
            style: const TextStyle(
              color: Color(0xFF6F8F2C),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Confidence: $confidence',
            style: const TextStyle(
              color: Color(0xFF6F8F2C),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              'Recommended Treatment: $treatment',
              style: const TextStyle(
                color: Color(0xFF6F8F2C),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF97B647),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'view details',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}