import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/app_notify.dart';
import 'package:grad_project/features/community/data/models/message_model.dart';
import 'package:grad_project/features/community/data/services/chat_service.dart';
import 'package:grad_project/image_helper.dart';

class ChatScreen extends StatefulWidget {
  final String itemId;
  final String itemName;
  final String otherUserId;
  final String otherUserName;

  const ChatScreen({
    super.key,
    required this.itemId,
    required this.itemName,
    required this.otherUserId,
    required this.otherUserName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _chatService = ChatService();
  final _scrollCtrl = ScrollController();
  final _focusNode = FocusNode();
  final _picker = ImagePicker();

  String _chatId = '';
  bool _loading = true;
  bool _sending = false;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _initChat();
    _msgCtrl.addListener(() {
      final typing = _msgCtrl.text.isNotEmpty;
      if (typing != _isTyping) setState(() => _isTyping = typing);
    });
  }

  Future<void> _initChat() async {
    final chatId = await _chatService.getOrCreateChat(
      itemId: widget.itemId,
      itemName: widget.itemName,
      otherUserId: widget.otherUserId,
      otherUserName: widget.otherUserName,
    );
    if (mounted) {
      setState(() { _chatId = chatId; _loading = false; });
      _chatService.markRead(chatId);
      _scrollToBottom();
    }
  }

  void _scrollToBottom({bool animated = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        if (animated) {
          _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        } else {
          _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
        }
      }
    });
  }

  Future<void> _sendText() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _chatId.isEmpty || _sending) return;
    _msgCtrl.clear();
    setState(() => _sending = true);
    await _chatService.sendMessage(chatId: _chatId, text: text);
    if (mounted) setState(() => _sending = false);
    _scrollToBottom(animated: true);
  }

  Future<void> _sendImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null || !mounted) return;
    setState(() => _sending = true);
    try {
      final url = await ImageHelper.uploadToCloudinary(File(file.path));
      if (url != null && _chatId.isNotEmpty) {
        await _chatService.sendMessage(chatId: _chatId, imageUrl: url);
        _scrollToBottom(animated: true);
      }
    } catch (_) {
      if (mounted) AppNotify.error(context, 'Failed to send image');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showReactionPicker(BuildContext context, MessageModel msg) {
    const emojis = ['❤️', '😂', '😮', '😢', '👍', '🔥'];
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final myReaction = msg.reactions[myUid];

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: emojis.map((e) => GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  if (myReaction == e) {
                    _chatService.removeReaction(_chatId, msg.id);
                  } else {
                    _chatService.addReaction(_chatId, msg.id, e);
                    HapticFeedback.lightImpact();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: myReaction == e ? kLightGreen : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(e, style: TextStyle(fontSize: 26)),
                ),
              )).toList(),
            ),
            SizedBox(height: 16),
            if (msg.senderId == (FirebaseAuth.instance.currentUser?.uid ?? ''))
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _chatService.deleteMessage(_chatId, msg.id);
                },
                icon: Icon(Icons.delete_outline_rounded, color: kDanger),
                label: Text('Delete message', style: TextStyle(color: kDanger)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final p = name.trim().split(' ');
    if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
    if (p.isNotEmpty && p[0].isNotEmpty) return p[0][0].toUpperCase();
    return '?';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime dt) {
    final now = DateTime.now();
    if (_isSameDay(dt, now)) return 'Today';
    if (_isSameDay(dt, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).viewPadding.top + 10, 16, 14),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  ),
                ),
                SizedBox(width: 12),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  child: Text(_initials(widget.otherUserName),
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.otherUserName,
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      if (widget.itemName.isNotEmpty)
                        Text(widget.itemName,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.more_horiz_rounded, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // ── Messages ─────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: kMedGreen))
                : StreamBuilder<List<MessageModel>>(
                    stream: _chatService.getMessagesStream(_chatId),
                    builder: (context, snap) {
                      final msgs = snap.data ?? [];
                      if (msgs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(22),
                                decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                                child: Icon(Icons.chat_bubble_outline_rounded, size: 44, color: kDarkGreen),
                              ),
                              SizedBox(height: 16),
                              Text('No messages yet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.appTextDark)),
                              SizedBox(height: 6),
                              Text('Say hello to ${widget.otherUserName}! 👋',
                                  style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                            ],
                          ),
                        );
                      }

                      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                      return ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        itemCount: msgs.length,
                        itemBuilder: (_, i) {
                          final msg = msgs[i];
                          final isMe = msg.senderId == myUid;
                          final showDate = i == 0 || !_isSameDay(msgs[i].sentAt, msgs[i - 1].sentAt);
                          final showTail = i == msgs.length - 1 ||
                              msgs[i + 1].senderId != msg.senderId ||
                              msgs[i + 1].sentAt.difference(msg.sentAt).inMinutes > 2;

                          return Column(
                            children: [
                              if (showDate)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: kLightGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(_dayLabel(msg.sentAt),
                                        style: TextStyle(color: kDarkGreen, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                ),
                              _MessageBubble(
                                msg: msg,
                                isMe: isMe,
                                myUid: myUid,
                                showTail: showTail,
                                formatTime: _formatTime,
                                onLongPress: () => _showReactionPicker(context, msg),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
          ),

          // ── Input bar ─────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.of(context).viewInsets.bottom + 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
            ),
            child: Row(
              children: [
                // Image button
                GestureDetector(
                  onTap: _sendImage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.image_outlined, color: kDarkGreen, size: 22),
                  ),
                ),
                SizedBox(width: 10),
                // Text input
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: kLightGreen),
                    ),
                    child: TextField(
                      controller: _msgCtrl,
                      focusNode: _focusNode,
                      maxLines: 4,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendText(),
                      style: TextStyle(fontSize: 14, color: context.appTextDark),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(color: context.appTextGrey, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                // Send button
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _sending
                      ? Container(
                          width: 44, height: 44,
                          decoration: const BoxDecoration(color: kMedGreen, shape: BoxShape.circle),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                        )
                      : GestureDetector(
                          onTap: _sendText,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: _isTyping ? kDarkGreen : kMedGreen,
                              shape: BoxShape.circle,
                              boxShadow: _isTyping ? [BoxShadow(color: kDarkGreen.withValues(alpha: 0.4), blurRadius: 10)] : null,
                            ),
                            child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel msg;
  final bool isMe;
  final String myUid;
  final bool showTail;
  final String Function(DateTime) formatTime;
  final VoidCallback onLongPress;

  const _MessageBubble({
    required this.msg,
    required this.isMe,
    required this.myUid,
    required this.showTail,
    required this.formatTime,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (msg.deleted) {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text('Message deleted', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 13)),
        ),
      );
    }

    final hasReactions = msg.reactions.isNotEmpty;
    final reactionGroups = <String, int>{};
    for (final e in msg.reactions.values) {
      reactionGroups[e] = (reactionGroups[e] ?? 0) + 1;
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: hasReactions ? 18 : 4,
            left: isMe ? 60 : 0,
            right: isMe ? 0 : 60,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.68),
                decoration: BoxDecoration(
                  color: isMe ? kDarkGreen : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMe ? 18 : (showTail ? 4 : 18)),
                    bottomRight: Radius.circular(isMe ? (showTail ? 4 : 18) : 18),
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Image
                    if (msg.imageUrl != null)
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomLeft: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: msg.imageUrl!,
                          width: 220,
                          height: 200,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 220, height: 200,
                            color: kLightGreen,
                            child: Center(child: CircularProgressIndicator(color: kMedGreen)),
                          ),
                        ),
                      ),
                    // Text
                    if (msg.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        child: Text(msg.text,
                            style: TextStyle(color: isMe ? Colors.white : kTextDark, fontSize: 14, height: 1.4)),
                      ),
                    // Time + read
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 10, 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(formatTime(msg.sentAt),
                              style: TextStyle(
                                  color: isMe ? Colors.white.withValues(alpha: 0.65) : kTextGrey,
                                  fontSize: 10)),
                          if (isMe) ...[
                            SizedBox(width: 4),
                            Icon(
                              msg.readBy.length > 1 ? Icons.done_all_rounded : Icons.done_rounded,
                              size: 13,
                              color: msg.readBy.length > 1
                                  ? const Color(0xFF87CEEB)
                                  : Colors.white.withValues(alpha: 0.65),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Reactions
              if (hasReactions)
                Positioned(
                  bottom: -16,
                  right: isMe ? 4 : null,
                  left: isMe ? null : 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: reactionGroups.entries.map((e) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(e.key, style: TextStyle(fontSize: 13)),
                            if (e.value > 1) ...[
                              SizedBox(width: 2),
                              Text('${e.value}', style: TextStyle(fontSize: 11, color: context.appTextGrey)),
                            ],
                          ],
                        ),
                      )).toList(),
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
