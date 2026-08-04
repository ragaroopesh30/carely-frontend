import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/journal_entry.dart';
import 'repository/journal_repository.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository();
});

/// What the search field currently holds — empty means "show everything".
final journalSearchQueryProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

final journalEntriesProvider = FutureProvider.autoDispose<List<JournalEntry>>((
  ref,
) {
  final query = ref.watch(journalSearchQueryProvider);
  return ref
      .read(journalRepositoryProvider)
      .listEntries(query: query.isEmpty ? null : query);
});

class JournalComposeState {
  final bool isLoading;
  final String? error;

  const JournalComposeState({this.isLoading = false, this.error});

  JournalComposeState copyWith({bool? isLoading, String? error}) {
    return JournalComposeState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class JournalComposeController extends StateNotifier<JournalComposeState> {
  JournalComposeController(this._repository, this._ref)
    : super(const JournalComposeState());

  final JournalRepository _repository;
  final Ref _ref;

  Future<bool> save({
    String? title,
    required String content,
    String? moodLabel,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.createEntry(
        title: title,
        content: content,
        moodLabel: moodLabel,
      );
      _ref.invalidate(journalEntriesProvider);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final journalComposeControllerProvider =
    StateNotifierProvider.autoDispose<
      JournalComposeController,
      JournalComposeState
    >((ref) {
      return JournalComposeController(
        ref.read(journalRepositoryProvider),
        ref,
      );
    });
