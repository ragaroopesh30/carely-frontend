/// Something Carely is gently holding onto to check back in on.
class FollowUpTask {
  final String id;
  final String title;
  final DateTime scheduledFor;
  final String status;

  const FollowUpTask({
    required this.id,
    required this.title,
    required this.scheduledFor,
    required this.status,
  });

  factory FollowUpTask.fromJson(Map<String, dynamic> json) {
    return FollowUpTask(
      id: json["id"] as String,
      title: json["title"] as String,
      scheduledFor: DateTime.parse(json["scheduled_for"] as String),
      status: json["status"] as String,
    );
  }
}
