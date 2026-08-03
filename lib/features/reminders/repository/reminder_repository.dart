import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/follow_up_task.dart';

final _log = Logger();

class ReminderRepository {
  Future<List<FollowUpTask>> listPending({int limit = 5}) async {
    try {
      final response = await ApiClient.dio.get(
        '/follow-up-tasks',
        queryParameters: {"limit": limit},
      );

      return (response.data as List<dynamic>)
          .map((json) => FollowUpTask.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load reminders',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
