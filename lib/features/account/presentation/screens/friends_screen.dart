import 'package:flutter/material.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoading = false;
    final List<dynamic> friends = [];

    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF97B647),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Friends',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF97B647),
              ),
            )
          : friends.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.group_outlined,
                          size: 60,
                          color: Color(0xFF97B647),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No friends to show',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6F8F2C),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Friends will appear here after the backend is connected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF8F8677),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: friends.length,
                  itemBuilder: (context, index) {
                    return const SizedBox();
                  },
                ),
    );
  }
}