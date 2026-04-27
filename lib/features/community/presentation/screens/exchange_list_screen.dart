import 'package:flutter/material.dart';
import 'package:grad_project/features/community/data/models/exchange_item_model.dart';
import 'package:grad_project/features/community/presentation/screens/add_exchange_item_screen.dart';
import 'package:grad_project/features/community/presentation/screens/chat_screen.dart';

class ExchangeListScreen extends StatefulWidget {
  const ExchangeListScreen({super.key});

  @override
  State<ExchangeListScreen> createState() => _ExchangeListScreenState();
}

class _ExchangeListScreenState extends State<ExchangeListScreen> {
  final List<ExchangeItemModel> exchangeItems = [
    ExchangeItemModel(
      id: '1',
      itemName: 'Tomato Seeds',
      category: 'Seeds',
      description: 'Fresh tomato seeds available for exchange.',
      condition: 'Available',
      ownerName: 'Mariam',
      datePosted: DateTime.now(),
    ),
    ExchangeItemModel(
      id: '2',
      itemName: 'Small Garden Tool',
      category: 'Tools',
      description: 'Useful small tool for balcony gardening.',
      condition: 'Available',
      ownerName: 'Ahmed',
      datePosted: DateTime.now(),
    ),
  ];

  void _openAddItemScreen() async {
    final newItem = await Navigator.push<ExchangeItemModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExchangeItemScreen(),
      ),
    );

    if (newItem != null) {
      setState(() {
        exchangeItems.insert(0, newItem);
      });
    }
  }

  void _openChat(ExchangeItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          userName: item.ownerName,
          itemName: item.itemName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF97B647),
        elevation: 0,
        title: const Text(
          'Seed & Tool Exchange',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: exchangeItems.isEmpty
          ? const Center(
              child: Text(
                'No exchange items yet.\nAdd seeds or tools to share with others.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF6F8F2C),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exchangeItems.length,
              itemBuilder: (context, index) {
                final item = exchangeItems[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFFD9E3B8),
                        child: Icon(
                          item.category == 'Seeds'
                              ? Icons.grass
                              : item.category == 'Tools'
                                  ? Icons.handyman
                                  : Icons.local_florist,
                          color: const Color(0xFF6F8F2C),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.itemName,
                              style: const TextStyle(
                                color: Color(0xFF2F3A1F),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF6F8F2C),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _smallTag(item.category),
                                const SizedBox(width: 8),
                                _smallTag(item.condition),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _openChat(item),
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: Color(0xFF97B647),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddItemScreen,
        backgroundColor: const Color(0xFF97B647),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _smallTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFD9E3B8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF6F8F2C),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}