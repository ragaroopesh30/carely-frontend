import 'companion_interaction.dart';

class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  /// The interaction cues that came with this reply (chips, safety message,
  /// check-in prompts). Only ever set on an assistant message.
  final CompanionInteraction? interaction;

  const Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.interaction,
  });
}
