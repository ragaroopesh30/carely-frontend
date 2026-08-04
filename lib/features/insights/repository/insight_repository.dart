import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/weekly_insight.dart';

final _log = Logger();

class InsightRepository {
  Future<WeeklyInsight> getWeeklyInsight() async {
    try {
      final response = await ApiClient.dio.get('/insights/weekly');

      return WeeklyInsight.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      _log.e(
        'Failed to load the weekly insight',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
