import 'package:flutter/material.dart';

class SmartSuggestionsSection extends StatelessWidget {
  final VoidCallback onWeatherTap;
  final VoidCallback onPlantHealthTap;
  final VoidCallback onCareReminderTap;

  const SmartSuggestionsSection({
    super.key,
    required this.onWeatherTap,
    required this.onPlantHealthTap,
    required this.onCareReminderTap,
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      SmartSuggestion(
        icon: Icons.wb_sunny_outlined,
        title: 'Weather Tip',
        message: 'Check today’s weather before watering your plants.',
        onTap: onWeatherTap,
      ),
      SmartSuggestion(
        icon: Icons.health_and_safety_outlined,
        title: 'Plant Health',
        message: 'Review your recent diagnosis and follow the care advice.',
        onTap: onPlantHealthTap,
      ),
      SmartSuggestion(
        icon: Icons.water_drop_outlined,
        title: 'Care Reminder',
        message: 'Track watering and growth updates regularly.',
        onTap: onCareReminderTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Today’s Plant Tips',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF88A63C),
          ),
        ),
        const SizedBox(height: 14),
        Column(
          children: suggestions.map((item) {
            return InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFD9E3B8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF97B647),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.icon,
                      color: const Color(0xFF6F8F2C),
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.message,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Color(0xFF6F8F2C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Color(0xFF6F8F2C),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class SmartSuggestion {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;

  SmartSuggestion({
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
  });
}