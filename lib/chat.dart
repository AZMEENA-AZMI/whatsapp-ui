class Chat {
  final String name;
  final String lastMessage;
  final String time;
  final String avatarUrl;
  final int unreadCount;
  final int chatId;
  final int otherUserId;
  final int lastSenderId;
  final String lastStatus;

  const Chat({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.avatarUrl,
    this.unreadCount = 0,
    this.chatId = 0,
    this.otherUserId = 0,
    this.lastSenderId = 0,
    this.lastStatus = 'sent',
  });
}