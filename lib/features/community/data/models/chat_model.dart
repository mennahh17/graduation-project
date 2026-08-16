class ChatModel {
  final String id;
  final String userName;
  final String itemName;
  final String lastMessage;
  final DateTime lastMessageTime;

  ChatModel({
    required this.id,
    required this.userName,
    required this.itemName,
    required this.lastMessage,
    required this.lastMessageTime,
  });
}
