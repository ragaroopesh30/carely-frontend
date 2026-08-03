import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/goal_progress.dart';

final _log = Logger();

class GoalRepository {
  Future<List<GoalProgress>> listGoals() async {
    try {
      final response = await ApiClient.dio.get('/goals');

      return (response.data as List<dynamic>)
          .map((json) => GoalProgress.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load goal progress',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
