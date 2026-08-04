import 'models/mood_entry.dart';

/// Collapses raw check-ins to at most one point per calendar day (the
/// day's latest entry), so a person who logs three times in one day still
/// produces one point on a trend, not three crowded together.
List<MoodEntry> lastMoodPerDay(List<MoodEntry> entries, {int days = 7}) {
  final byDay = <DateTime, MoodEntry>{};
  for (final entry in entries) {
    final day = DateTime(
      entry.createdAt.year,
      entry.createdAt.month,
      entry.createdAt.day,
    );
    final existing = byDay[day];
    if (existing == null || entry.createdAt.isAfter(existing.createdAt)) {
      byDay[day] = entry;
    }
  }

  final sortedDays = byDay.keys.toList()..sort();
  final recentDays = sortedDays.length > days
      ? sortedDays.sublist(sortedDays.length - days)
      : sortedDays;
  return [for (final day in recentDays) byDay[day]!];
}

/// Consecutive calendar days with at least one check-in, counting back from
/// today. Today not having a check-in yet doesn't zero out yesterday's
/// streak — it just hasn't been extended yet.
int currentMoodStreak(List<MoodEntry> entries) {
  if (entries.isEmpty) return 0;

  final days = entries
      .map(
        (e) => DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day),
      )
      .toSet();

  final today = DateTime.now();
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
  }

  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

List<MoodEntry> sortedMoodDescending(List<MoodEntry> entries) {
  return [...entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

enum MoodTrend { calmer, rougher, steady }

/// Compares this week's average score to the previous week's — same
/// fixed-threshold heuristic the backend uses for the relationship trend,
/// just computed here since the raw entries are already on the client.
/// Returns null when either week has no check-ins at all, rather than
/// guessing at a trend with nothing to compare.
MoodTrend? moodTrend(List<MoodEntry> entries, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final weekStart = today.subtract(const Duration(days: 7));
  final priorWeekStart = today.subtract(const Duration(days: 14));

  final thisWeek = entries.where((entry) => entry.createdAt.isAfter(weekStart));
  final priorWeek = entries.where(
    (entry) =>
        entry.createdAt.isAfter(priorWeekStart) &&
        !entry.createdAt.isAfter(weekStart),
  );

  if (thisWeek.isEmpty || priorWeek.isEmpty) return null;

  final thisAverage =
      thisWeek.map((entry) => entry.score).reduce((a, b) => a + b) /
      thisWeek.length;
  final priorAverage =
      priorWeek.map((entry) => entry.score).reduce((a, b) => a + b) /
      priorWeek.length;

  const threshold = 1.0;
  if (thisAverage - priorAverage >= threshold) return MoodTrend.calmer;
  if (priorAverage - thisAverage >= threshold) return MoodTrend.rougher;
  return MoodTrend.steady;
}
