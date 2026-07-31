import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_state.dart';
import 'chat_controller.dart';
import 'repository/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(
    ref.read(chatRepositoryProvider),
  );
});