import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/mood_entry.dart';

final _log = Logger();

class MoodRepository {
  Future<List<MoodEntry>> listCheckIns({int limit = 60}) async {
    try {
      final response = await ApiClient.dio.get(
        '/mood',
        queryParameters: {"limit": limit},
      );

      return (response.data as List<dynamic>)
          .map((json) => MoodEntry.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load mood check-ins',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }

  Future<MoodEntry> createCheckIn({
    required int score,
    String? label,
    String? note,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/mood',
        data: {
          "score": score,
          "label": ?label,
          if (note != null && note.isNotEmpty) "note": note,
        },
      );

      return MoodEntry.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _log.e(
        'Failed to log a mood check-in',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
