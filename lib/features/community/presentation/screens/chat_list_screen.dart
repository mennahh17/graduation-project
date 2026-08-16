import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/community/data/services/chat_service.dart';
import 'package:grad_project/features/community/presentation/screens/chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final time = timestamp.toDate() as DateTime;
      final now = DateTime.now();
      final diff = now.difference(time);
      if (diff.inMinutes < 1) return 'now';
      if (diff.inHours < 1) return '${diff.inMinutes}m';
      if (diff.inDays < 1) return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      if (diff.inDays < 7) return '${diff.inDays}d';
      return '${time.day}/${time.month}';
    } catch (_) {
      return '';
    }
  }

  String _initials(String name) {
    final p = name.trim().split(' ');
    if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
    if (p.isNotEmpty && p[0].isNotEmpty) return p[0][0].toUpperCase();
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).viewPadding.top + 14, 20, 22),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -5,
                    child: Icon(Icons.chat_bubble_rounded, size: 90,
                        color: Colors.white.withValues(alpha: 0.09))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text('Messages 💬',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('Your plant conversations',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),

          // ── Chat list ─────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: chatService.getUserChatsStream(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: kMedGreen));
                }

                final chats = snap.data ?? [];

                if (chats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(26),
                          decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                          child: Icon(Icons.chat_bubble_outline_rounded, size: 52, color: kDarkGreen),
                        ),
                        SizedBox(height: 20),
                        Text('No conversations yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
                        SizedBox(height: 8),
                        Text('Start chatting from the Exchange section',
                            style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  itemCount: chats.length,
                  separatorBuilder: (_, __) => SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final chat = chats[i];
                    final participants = List<String>.from(chat['participants'] ?? []);
                    final otherUid = participants.firstWhere((id) => id != myUid, orElse: () => '');
                    final names = Map<String, String>.from(chat['participant_names'] ?? {});
                    final otherName = names[otherUid] ?? 'User';
                    final itemName = chat['item_name'] ?? '';
                    final lastMsg = chat['last_message'] ?? '';
                    final time = _formatTime(chat['last_message_time']);
                    final isPhoto = lastMsg == '📷 Photo';

                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          itemId: chat['item_id'] ?? '',
                          itemName: itemName,
                          otherUserId: otherUid,
                          otherUserName: otherName,
                        ),
                      )),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
                        ),
                        child: Row(
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: kLightGreen,
                              child: Text(_initials(otherName),
                                  style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                            SizedBox(width: 14),
                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(otherName,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                                  SizedBox(height: 2),
                                  if (itemName.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      margin: const EdgeInsets.only(bottom: 4),
                                      decoration: BoxDecoration(
                                        color: kLightGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(itemName,
                                          style: TextStyle(color: kDarkGreen, fontSize: 11, fontWeight: FontWeight.w600)),
                                    ),
                                  Row(
                                    children: [
                                      if (isPhoto)
                                        Icon(Icons.image_outlined, size: 13, color: context.appTextGrey),
                                      if (isPhoto) SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          lastMsg.isEmpty ? 'Start conversation' : lastMsg,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: lastMsg.isEmpty ? kTextGrey : kTextGrey,
                                            fontSize: 13,
                                            fontStyle: lastMsg.isEmpty ? FontStyle.italic : FontStyle.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Time
                            if (time.isNotEmpty)
                              Text(time, style: TextStyle(color: context.appTextGrey, fontSize: 11)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
