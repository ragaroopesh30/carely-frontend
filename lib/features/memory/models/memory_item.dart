/// A single thing Carely remembers about the user.
class MemoryItem {
  final String id;
  final String? title;
  final String content;
  final String category;

  const MemoryItem({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
  });

  factory MemoryItem.fromJson(Map<String, dynamic> json) {
    return MemoryItem(
      id: json["id"] as String,
      title: json["title"] as String?,
      content: json["content"] as String,
      category: json["category"] as String,
    );
  }
}
