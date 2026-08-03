import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../models/chat_request.dart';
import '../models/chat_response.dart';

class ChatRepository {
  Future<ChatResponse> sendMessage(String message, {String? conversationId}) async {
    try {
      final response = await ApiClient.dio.post(
        "/conversation/chat",
        data: ChatRequest(
          message: message,
          conversationId: conversationId,
        ).toJson(),
      );

      return ChatResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data["detail"] ?? "Unable to send message",
      );
    }
  }
}