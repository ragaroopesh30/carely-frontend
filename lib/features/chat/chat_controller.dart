import 'package:dio/dio.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_state.dart';
import 'models/message.dart';
import 'repository/chat_repository.dart';

class ChatController extends StateNotifier<ChatState> {
  final ChatRepository _repository;

  ChatController(this._repository) : super(const ChatState());

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final userMessage = Message(
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      clearFailure: true,
    );

    await _deliver(trimmed);
  }

  /// Resend the message that failed last, without duplicating it in the list.
  Future<void> retry() async {
    final pending = state.pendingText;
    if (pending == null || state.isLoading) return;

    state = state.copyWith(isLoading: true, clearFailure: true);
    await _deliver(pending);
  }

  Future<void> _deliver(String text) async {
    try {
      final response = await _repository.sendMessage(
        text,
        conversationId: state.conversationId,
      );

      if (!mounted) return;
      state = state.copyWith(
        messages: [
          ...state.messages,
          Message(
            text: response.reply,
            isUser: false,
            timestamp: DateTime.now(),
            interaction: response.interaction,
          ),
        ],
        isLoading: false,
        clearFailure: true,
        conversationId: response.conversationId,
      );
    } on DioException catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        failure: e.response?.statusCode == 401
            ? ChatFailure.unauthorized
            : ChatFailure.network,
        pendingText: text,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        failure: ChatFailure.network,
        pendingText: text,
      );
    }
  }
}
