/// A heuristic read on the user's primary relationship, as Carely's
/// backend computes it — see RelationshipInsightService for the exact,
/// fully explainable methodology behind healthScore.
class RelationshipInsight {
  final String? personName;
  final int? healthScore;
  final String? trendSummary;
  final String? noticedPattern;
  final List<String> conversationOpeners;

  const RelationshipInsight({
    required this.personName,
    required this.healthScore,
    required this.trendSummary,
    required this.noticedPattern,
    required this.conversationOpeners,
  });

  factory RelationshipInsight.fromJson(Map<String, dynamic> json) {
    return RelationshipInsight(
      personName: json["person_name"] as String?,
      healthScore: json["health_score"] as int?,
      trendSummary: json["trend_summary"] as String?,
      noticedPattern: json["noticed_pattern"] as String?,
      conversationOpeners: (json["conversation_openers"] as List<dynamic>)
          .map((opener) => opener as String)
          .toList(),
    );
  }
}
