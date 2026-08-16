import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/community/data/models/exchange_item_model.dart';
import 'package:grad_project/features/community/data/services/exchange_item_service.dart';
import 'package:grad_project/features/community/presentation/screens/add_exchange_item_screen.dart';
import 'package:grad_project/features/community/presentation/screens/chat_screen.dart';

class ExchangeListScreen extends StatelessWidget {
  const ExchangeListScreen({super.key});

  void _openChat(BuildContext context, ExchangeItemModel item) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ChatScreen(
        itemId: item.id,
        itemName: item.itemName,
        otherUserId: item.ownerId,
        otherUserName: item.ownerName,
      ),
    ));
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Seeds': return const Color(0xFF52B788);
      case 'Tools': return const Color(0xFF3A9EDD);
      default: return const Color(0xFF9B59B6);
    }
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Seeds': return Icons.grass_rounded;
      case 'Tools': return Icons.handyman_rounded;
      default: return Icons.local_florist_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ExchangeItemService();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).viewPadding.top + 14, 20, 24),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -5,
                    child: Icon(Icons.swap_horiz_rounded, size: 100, color: Colors.white.withValues(alpha: 0.09))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text('Exchange Market 🌱', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('Trade seeds, tools & plants', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),

          // ── Items list ────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<ExchangeItemModel>>(
              stream: service.getExchangeItemsStream(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: kMedGreen));
                }

                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                          child: Icon(Icons.swap_horiz_rounded, size: 48, color: kDarkGreen),
                        ),
                        SizedBox(height: 20),
                        Text('No items yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
                        SizedBox(height: 8),
                        Text('Be the first to share seeds or tools!', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final catColor = _categoryColor(item.category);
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          // Image / icon
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: item.imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: item.imageUrl,
                                    width: 72, height: 72, fit: BoxFit.cover,
                                    placeholder: (_, __) => _iconBox(item.category, catColor),
                                    errorWidget: (_, __, ___) => _iconBox(item.category, catColor),
                                  )
                                : _iconBox(item.category, catColor),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.itemName,
                                    style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                                SizedBox(height: 4),
                                Text(item.description,
                                    maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.appTextGrey, fontSize: 12, height: 1.4)),
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    _Tag(item.category, catColor),
                                    SizedBox(width: 6),
                                    _Tag(item.condition,
                                        item.condition == 'Available' ? kMedGreen : kWarning),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Text('By ${item.ownerName}',
                                    style: TextStyle(color: context.appTextGrey, fontSize: 11)),
                              ],
                            ),
                          ),
                          SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _openChat(context, item),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.chat_bubble_outline_rounded, color: kDarkGreen, size: 20),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExchangeItemScreen())),
        backgroundColor: kDarkGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: Icon(Icons.add_rounded),
        label: Text('Add Item', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _iconBox(String cat, Color color) {
    return Container(
      width: 72, height: 72,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
      child: Icon(_categoryIcon(cat), color: color, size: 32),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
