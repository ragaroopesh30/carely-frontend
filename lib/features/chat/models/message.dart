class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}