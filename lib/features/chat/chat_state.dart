import 'models/message.dart';

/// Why a send failed — drives what the UI offers the user next.
enum ChatFailure { network, unauthorized }

class ChatState {
  final List<Message> messages;
  final bool isLoading;

  /// Set when the last send failed. The user's message stays in [messages] and
  /// the UI offers a retry, rather than faking a reply from Carely.
  final ChatFailure? failure;

  /// The text to resend when the user taps retry.
  final String? pendingText;

  /// The backend conversation this transcript belongs to. Sent back on every
  /// send so Carely's replies have access to this thread's history.
  final String? conversationId;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.failure,
    this.pendingText,
    this.conversationId,
  });

  bool get hasFailure => failure != null;

  /// Only the most recent Carely reply's action chips/cues stay relevant.
  int get lastAssistantMessageIndex =>
      messages.lastIndexWhere((message) => !message.isUser);

  ChatState copyWith({
    List<Message>? messages,
    bool? isLoading,
    ChatFailure? failure,
    String? pendingText,
    String? conversationId,
    bool clearFailure = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
      pendingText: clearFailure ? null : (pendingText ?? this.pendingText),
      conversationId: conversationId ?? this.conversationId,
    );
  }
}
