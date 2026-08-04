class ThemeWeight {
  final String label;
  final double weight;

  const ThemeWeight({required this.label, required this.weight});

  factory ThemeWeight.fromJson(Map<String, dynamic> json) {
    return ThemeWeight(
      label: json["label"] as String,
      weight: (json["weight"] as num).toDouble(),
    );
  }
}

/// A reflective summary of the last 7 days, as Carely's backend computes it.
class WeeklyInsight {
  final String summary;
  final String? dominantMoodLabel;
  final double? averageScore;
  final int checkIns;
  final int checkInsTotal;
  final List<ThemeWeight> topThemes;

  const WeeklyInsight({
    required this.summary,
    required this.dominantMoodLabel,
    required this.averageScore,
    required this.checkIns,
    required this.checkInsTotal,
    required this.topThemes,
  });

  factory WeeklyInsight.fromJson(Map<String, dynamic> json) {
    return WeeklyInsight(
      summary: json["summary"] as String,
      dominantMoodLabel: json["dominant_mood_label"] as String?,
      averageScore: (json["average_score"] as num?)?.toDouble(),
      checkIns: json["check_ins"] as int,
      checkInsTotal: json["check_ins_total"] as int,
      topThemes: (json["top_themes"] as List<dynamic>)
          .map((json) => ThemeWeight.fromJson(json as Map<String, dynamic>))
          .toList(),
    );
  }
}
