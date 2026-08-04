import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/journal_entry.dart';

final _log = Logger();

class JournalRepository {
  Future<List<JournalEntry>> listEntries({String? query, int limit = 30}) async {
    try {
      final response = await ApiClient.dio.get(
        '/journal',
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) "q": query.trim(),
          "limit": limit,
        },
      );

      return (response.data as List<dynamic>)
          .map((json) => JournalEntry.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load journal entries',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }

  Future<JournalEntry> createEntry({
    String? title,
    required String content,
    String? moodLabel,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/journal',
        data: {
          if (title != null && title.trim().isNotEmpty) "title": title.trim(),
          "content": content,
          "mood_label": ?moodLabel,
        },
      );

      return JournalEntry.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _log.e(
        'Failed to save a journal entry',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
