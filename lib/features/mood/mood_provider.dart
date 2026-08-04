import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/mood_entry.dart';
import 'repository/mood_repository.dart';

final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  return MoodRepository();
});

/// Re-fetched each time something watches it, so logging a new mood is
/// reflected immediately wherever this is shown.
final moodCheckInsProvider = FutureProvider.autoDispose<List<MoodEntry>>((ref) {
  return ref.read(moodRepositoryProvider).listCheckIns();
});

class MoodLogState {
  final bool isLoading;
  final String? error;

  const MoodLogState({this.isLoading = false, this.error});

  MoodLogState copyWith({bool? isLoading, String? error}) {
    return MoodLogState(isLoading: isLoading ?? this.isLoading, error: error);
  }
}

class MoodLogController extends StateNotifier<MoodLogState> {
  MoodLogController(this._repository, this._ref) : super(const MoodLogState());

  final MoodRepository _repository;
  final Ref _ref;

  Future<bool> logMood({
    required int score,
    required String label,
    String? note,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.createCheckIn(score: score, label: label, note: note);
      // Whoever is watching the list (this screen, Home) picks up the new
      // entry on next build instead of showing a stale snapshot.
      _ref.invalidate(moodCheckInsProvider);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final moodLogControllerProvider =
    StateNotifierProvider.autoDispose<MoodLogController, MoodLogState>((ref) {
      return MoodLogController(ref.read(moodRepositoryProvider), ref);
    });
