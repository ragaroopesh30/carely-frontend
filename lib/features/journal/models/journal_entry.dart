/// A single journal entry, as Carely's backend stores it.
class JournalEntry {
  final String id;
  final String? title;
  final String content;
  final String? moodLabel;
  final DateTime createdAt;

  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.moodLabel,
    required this.createdAt,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json["id"] as String,
      title: json["title"] as String?,
      content: json["content"] as String,
      moodLabel: json["mood_label"] as String?,
      createdAt: DateTime.parse(json["created_at"] as String).toLocal(),
    );
  }
}
