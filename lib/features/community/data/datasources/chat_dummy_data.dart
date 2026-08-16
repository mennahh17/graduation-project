import 'package:flutter/material.dart';
import 'package:grad_project/features/community/data/models/chat_model.dart';

class ChatDummyData {
  static final ValueNotifier<List<ChatModel>> chatsNotifier =
      ValueNotifier<List<ChatModel>>([]);

  static final Map<String, List<Map<String, dynamic>>> _messagesByChatId = {};

  static List<ChatModel> get chats => chatsNotifier.value;

  static String getChatId({
    required String userName,
    required String itemName,
  }) {
    return '${userName}_$itemName';
  }

  static List<Map<String, dynamic>> getMessages({
    required String userName,
    required String itemName,
  }) {
    final chatId = getChatId(userName: userName, itemName: itemName);

    _messagesByChatId.putIfAbsent(
      chatId,
      () => [
        {
          'text': 'Hi, is this item still available?',
          'isMe': false,
        },
        {
          'text': 'Yes, it is available.',
          'isMe': true,
        },
      ],
    );

    return _messagesByChatId[chatId]!;
  }

  static void addMessage({
    required String userName,
    required String itemName,
    required String text,
    required bool isMe,
  }) {
    final chatId = getChatId(userName: userName, itemName: itemName);

    final messages = getMessages(
      userName: userName,
      itemName: itemName,
    );

    messages.add({
      'text': text,
      'isMe': isMe,
    });

    createOrUpdateChat(
      userName: userName,
      itemName: itemName,
      lastMessage: text,
    );
  }

  static void createOrUpdateChat({
    required String userName,
    required String itemName,
    required String lastMessage,
  }) {
    final currentChats = List<ChatModel>.from(chatsNotifier.value);
    final chatId = getChatId(userName: userName, itemName: itemName);

    final existingIndex = currentChats.indexWhere((chat) => chat.id == chatId);

    final chat = ChatModel(
      id: chatId,
      userName: userName,
      itemName: itemName,
      lastMessage: lastMessage,
      lastMessageTime: DateTime.now(),
    );

    if (existingIndex == -1) {
      currentChats.insert(0, chat);
    } else {
      currentChats.removeAt(existingIndex);
      currentChats.insert(0, chat);
    }

    chatsNotifier.value = currentChats;
  }
}
