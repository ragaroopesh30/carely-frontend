import 'package:flutter_test/flutter_test.dart';

import 'package:carely/features/mood/models/mood_entry.dart';
import 'package:carely/features/mood/mood_utils.dart';

MoodEntry entry({required int daysAgo, required int score, DateTime? now}) {
  final base = now ?? DateTime(2026, 8, 4);
  return MoodEntry(
    id: 'id-$daysAgo-$score',
    score: score,
    label: null,
    note: null,
    createdAt: base.subtract(Duration(days: daysAgo)),
  );
}

void main() {
  final now = DateTime(2026, 8, 4);

  test('returns null without both a this-week and a prior-week entry', () {
    expect(moodTrend([], now: now), isNull);
    expect(
      moodTrend([entry(daysAgo: 1, score: 8, now: now)], now: now),
      isNull,
    );
  });

  test('detects a calmer week when the average score rose enough', () {
    final entries = [
      entry(daysAgo: 10, score: 3, now: now),
      entry(daysAgo: 1, score: 8, now: now),
    ];

    expect(moodTrend(entries, now: now), MoodTrend.calmer);
  });

  test('detects a rougher week when the average score fell enough', () {
    final entries = [
      entry(daysAgo: 10, score: 8, now: now),
      entry(daysAgo: 1, score: 3, now: now),
    ];

    expect(moodTrend(entries, now: now), MoodTrend.rougher);
  });

  test('holds steady within the threshold', () {
    final entries = [
      entry(daysAgo: 10, score: 6, now: now),
      entry(daysAgo: 1, score: 6, now: now),
    ];

    expect(moodTrend(entries, now: now), MoodTrend.steady);
  });
}
