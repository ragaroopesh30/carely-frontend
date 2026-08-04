import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/weekly_insight.dart';
import 'repository/insight_repository.dart';

final insightRepositoryProvider = Provider<InsightRepository>((ref) {
  return InsightRepository();
});

final weeklyInsightProvider = FutureProvider.autoDispose<WeeklyInsight>((ref) {
  return ref.read(insightRepositoryProvider).getWeeklyInsight();
});
