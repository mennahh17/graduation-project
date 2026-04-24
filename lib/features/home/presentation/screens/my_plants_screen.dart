import 'package:flutter/material.dart';

class MyPlantsScreen extends StatelessWidget {
  const MyPlantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> plants = [
      {
        'name': 'Strawberry plant',
        'description':
            'Bright green leaves surround several ripe red strawberries and some unripe green ones. The plant appears healthy and is placed outdoors in a garden setting.',
        'image': 'assets/images/strawberry.png',
      },
      {
        'name': 'Aloe vera',
        'description':
            'Aloe vera plant with thick green leaves. It looks healthy and well-maintained.',
        'image': 'assets/images/aloe_vera.png',
      },
      {
        'name': 'Tomato plant',
        'description':
            'Tomato plant with green leaves and red tomatoes. The plant appears fresh and productive.',
        'image': 'assets/images/tomato.png',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF94B447),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.menu,
                  color: Colors.white,
                  size: 32,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 20),
              const Text(
                'My plants',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 33,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView.separated(
                  itemCount: plants.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 22),
                  itemBuilder: (context, index) {
                    final plant = plants[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5EEDB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plant['name']!,
                                    style: const TextStyle(
                                      color: Color(0xFF94B447),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    plant['description']!,
                                    style: const TextStyle(
                                      color: Color(0xFF94B447),
                                      fontSize: 13,
                                      height: 1.4,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              plant['image']!,
                              width: 78,
                              height: 78,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 78,
                                  height: 78,
                                  color: Colors.white,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.image_not_supported_outlined,
                                    color: Color(0xFF94B447),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}