/// A suggested next thing to say, rendered as a tappable chip.
class CompanionAction {
  final String id;
  final String label;
  final String prompt;

  const CompanionAction({
    required this.id,
    required this.label,
    required this.prompt,
  });

  factory CompanionAction.fromJson(Map<String, dynamic> json) {
    return CompanionAction(
      id: json["id"] as String,
      label: json["label"] as String,
      prompt: json["prompt"] as String,
    );
  }
}

/// Small, optional interaction cues that ride along with a Carely reply.
class CompanionInteraction {
  final String mode;
  final CompanionAction nextAction;
  final List<CompanionAction> actions;
  final String? checkInPrompt;
  final String? moodCheckInPrompt;
  final String? safetyMessage;

  const CompanionInteraction({
    required this.mode,
    required this.nextAction,
    required this.actions,
    this.checkInPrompt,
    this.moodCheckInPrompt,
    this.safetyMessage,
  });

  factory CompanionInteraction.fromJson(Map<String, dynamic> json) {
    return CompanionInteraction(
      mode: json["mode"] as String,
      nextAction: CompanionAction.fromJson(
        json["next_action"] as Map<String, dynamic>,
      ),
      actions: (json["actions"] as List<dynamic>)
          .map(
            (action) =>
                CompanionAction.fromJson(action as Map<String, dynamic>),
          )
          .toList(),
      checkInPrompt: json["check_in_prompt"] as String?,
      moodCheckInPrompt: json["mood_check_in_prompt"] as String?,
      safetyMessage: json["safety_message"] as String?,
    );
  }
}
