import 'package:flutter/material.dart';
import 'package:grad_project/features/home/presentation/widgets/custom_app_drawer.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

class SearchScreen extends StatefulWidget {
  final String userName;

  const SearchScreen({
    super.key,
    required this.userName,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<_PlantItem> plants = [
    _PlantItem(name: 'Strawberry', imagePath: 'strawberry.png'),
    _PlantItem(name: 'Aloe vera', imagePath: 'alora.jpg'),
    _PlantItem(name: 'Tomato', imagePath: 'tomato.jpg'),
    _PlantItem(name: 'Pepper', imagePath: 'pepper.webp'),
  ];

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      drawer: CustomAppDrawer(
        userName: widget.userName,
        currentRoute: 'search',
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) {
                      return IconButton(
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                        icon: const Icon(
                          Icons.menu,
                          color: Color(0xFF97B647),
                          size: 30,
                        ),
                      );
                    },
                  ),

                  /// ✅ هنا التعديل
                  IconButton(
                    onPressed: _openNotifications,
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF97B647),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Search',
                style: TextStyle(
                  color: Color(0xFF97B647),
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF97B647),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Looking for...',
                    hintStyle: TextStyle(
                      color: Color(0xFF5F6F2A),
                      fontSize: 15,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Color(0xFF5F6F2A),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 58),
              const Text(
                'Plants',
                style: TextStyle(
                  color: Color(0xFF97B647),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 115,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: plants.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final plant = plants[index];
                    return SizedBox(
                      width: 70,
                      child: Column(
                        children: [
                          ClipOval(
                            child: Image.asset(
                              plant.imagePath,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 64,
                                  height: 64,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.local_florist,
                                    color: Color(0xFF97B647),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            plant.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF97B647),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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

class _PlantItem {
  final String name;
  final String imagePath;

  _PlantItem({
    required this.name,
    required this.imagePath,
  });
}