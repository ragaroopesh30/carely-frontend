/// A standing goal, with how much of it Carely has actually seen through.
class GoalProgress {
  final String goalId;
  final String title;
  final String content;
  final int completedSteps;
  final int totalSteps;
  final String? nextStep;

  const GoalProgress({
    required this.goalId,
    required this.title,
    required this.content,
    required this.completedSteps,
    required this.totalSteps,
    this.nextStep,
  });

  bool get hasSteps => totalSteps > 0;

  factory GoalProgress.fromJson(Map<String, dynamic> json) {
    return GoalProgress(
      goalId: json["goal_id"] as String,
      title: json["title"] as String,
      content: json["content"] as String,
      completedSteps: json["completed_steps"] as int,
      totalSteps: json["total_steps"] as int,
      nextStep: json["next_step"] as String?,
    );
  }
}
