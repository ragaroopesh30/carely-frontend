import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/relationship_insight.dart';

final _log = Logger();

class RelationshipRepository {
  Future<RelationshipInsight> getInsight() async {
    try {
      final response = await ApiClient.dio.get('/relationships/insight');

      return RelationshipInsight.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      _log.e(
        'Failed to load the relationship insight',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
