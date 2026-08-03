import 'companion_interaction.dart';

class ChatResponse {
  final String reply;
  final String conversationId;
  final CompanionInteraction interaction;

  ChatResponse({
    required this.reply,
    required this.conversationId,
    required this.interaction,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      reply: json["reply"],
      conversationId: json["conversation_id"],
      interaction: CompanionInteraction.fromJson(
        json["interaction"] as Map<String, dynamic>,
      ),
    );
  }
}
