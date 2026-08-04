import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/relationship_insight.dart';
import 'repository/relationship_repository.dart';

final relationshipRepositoryProvider = Provider<RelationshipRepository>((
  ref,
) {
  return RelationshipRepository();
});

final relationshipInsightProvider =
    FutureProvider.autoDispose<RelationshipInsight>((ref) {
      return ref.read(relationshipRepositoryProvider).getInsight();
    });
