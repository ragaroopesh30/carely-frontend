/// A single mood check-in, as Carely's backend stores it.
class MoodEntry {
  final String id;
  final int score;
  final String? label;
  final String? note;
  final DateTime createdAt;

  const MoodEntry({
    required this.id,
    required this.score,
    required this.label,
    required this.note,
    required this.createdAt,
  });

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json["id"] as String,
      score: json["score"] as int,
      label: json["label"] as String?,
      note: json["note"] as String?,
      createdAt: DateTime.parse(json["created_at"] as String).toLocal(),
    );
  }
}
