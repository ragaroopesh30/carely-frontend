import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../core/api/api_client.dart';
import '../models/memory_item.dart';

final _log = Logger();

class MemoryRepository {
  /// The user's standing goals — mirrors what Carely already surfaces to
  /// itself as "what they are working toward" when replying.
  Future<List<MemoryItem>> listGoals({int limit = 5}) async {
    try {
      final response = await ApiClient.dio.get(
        '/memory',
        queryParameters: {"category": "goal", "limit": limit},
      );

      return (response.data as List<dynamic>)
          .map((json) => MemoryItem.fromJson(json as Map<String, dynamic>))
          // Filtered again here, not just relying on the backend's ?category
          // param — older/unmigrated backends silently ignore unknown query
          // params rather than rejecting them, which would otherwise leak
          // every memory (name, allergies, etc.) into a "goals" card.
          .where((memory) => memory.category == "goal")
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load goal memories',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }

  /// Sentimental moments the user has shared — a fond story, not a fact to
  /// be looked up.
  Future<List<MemoryItem>> listFondMemories({int limit = 5}) async {
    try {
      final response = await ApiClient.dio.get(
        '/memory',
        queryParameters: {"category": "moment", "limit": limit},
      );

      return (response.data as List<dynamic>)
          .map((json) => MemoryItem.fromJson(json as Map<String, dynamic>))
          .where((memory) => memory.category == "moment")
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load fond memories',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }

  /// Birthdays, anniversaries — dates worth highlighting rather than left to
  /// compete with everything else Carely remembers.
  Future<List<MemoryItem>> listSpecialDates() async {
    try {
      final response = await ApiClient.dio.get('/memory/special-dates');

      return (response.data as List<dynamic>)
          .map((json) => MemoryItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _log.e(
        'Failed to load special dates',
        error: '${e.type} ${e.response?.statusCode}: ${e.message}',
      );
      rethrow;
    }
  }
}
