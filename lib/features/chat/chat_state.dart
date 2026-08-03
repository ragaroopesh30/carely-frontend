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

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.failure,
    this.pendingText,
  });

  bool get hasFailure => failure != null;

  ChatState copyWith({
    List<Message>? messages,
    bool? isLoading,
    ChatFailure? failure,
    String? pendingText,
    bool clearFailure = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
      pendingText: clearFailure ? null : (pendingText ?? this.pendingText),
    );
  }
}
