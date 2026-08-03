import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/goal_progress.dart';
import 'repository/goal_repository.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});

/// Re-fetched each time something watches it, so returning to the home
/// screen after a chat always reflects the latest progress.
final goalProgressProvider = FutureProvider.autoDispose<List<GoalProgress>>((
  ref,
) {
  return ref.read(goalRepositoryProvider).listGoals();
});
