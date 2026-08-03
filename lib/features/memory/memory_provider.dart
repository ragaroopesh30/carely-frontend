import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/memory_item.dart';
import 'repository/memory_repository.dart';

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepository();
});

/// Re-fetched each time something watches it and disposed once nothing
/// does, so returning to the home screen always shows the latest goals
/// instead of a snapshot from app start.
final goalMemoriesProvider = FutureProvider.autoDispose<List<MemoryItem>>((
  ref,
) {
  return ref.read(memoryRepositoryProvider).listGoals(limit: 3);
});

final specialDatesProvider = FutureProvider.autoDispose<List<MemoryItem>>((
  ref,
) {
  return ref.read(memoryRepositoryProvider).listSpecialDates();
});

final fondMemoriesProvider = FutureProvider.autoDispose<List<MemoryItem>>((
  ref,
) {
  return ref.read(memoryRepositoryProvider).listFondMemories(limit: 3);
});
