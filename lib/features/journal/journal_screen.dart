import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/emotion_badge.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/gradient_fab.dart';
import '../../core/widgets/search_field.dart';
import '../../core/widgets/selectable_chip.dart';
import '../mood/mood_screen.dart' show kMoodLabelScores;
import 'journal_provider.dart';
import 'models/journal_entry.dart';

/// A different reflective question under the most recent entry each day,
/// rather than the same fixed sentence forever — same pattern used for the
/// backend's own rotating check-in prompts.
const _reflectionPrompts = [
  'What changed this time, do you think?',
  'What would you tell yourself if you read this again in a year?',
  'Is there a part of this you want to come back to?',
  'What does writing this down make you want to do next?',
];

String _reflectionPrompt() {
  final now = DateTime.now();
  final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
  return _reflectionPrompts[dayOfYear % _reflectionPrompts.length];
}

Emotion _emotionForLabel(String? label) {
  switch (label?.toLowerCase()) {
    case 'calm':
      return Emotion.calm;
    case 'joyful':
    case 'hopeful':
      return Emotion.joyful;
    case 'anxious':
    case 'frustrated':
      return Emotion.anxious;
    case 'low':
    case 'tired':
      return Emotion.low;
    default:
      return Emotion.calm;
  }
}

String _relativeDay(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diff = today.difference(day).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return '${diff}d ago';
  return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
}

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openComposer() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _JournalComposerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final palette = context.palette;
    final entriesAsync = ref.watch(journalEntriesProvider);

    return Scaffold(
      floatingActionButton: GradientFab(
        onPressed: _openComposer,
        tooltip: 'New entry',
      ),
      body: AppBackdrop(
        child: SafeArea(
          child: PageWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: palette.heading,
                    ),
                    Expanded(child: Text('Journal', style: texts.headlineSmall)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SearchField(
                  controller: _searchController,
                  hintText: 'Search entries...',
                  onChanged: (value) => ref
                      .read(journalSearchQueryProvider.notifier)
                      .state = value,
                ),
                const SizedBox(height: AppSpacing.xl),
                entriesAsync.when(
                  data: (entries) {
                    if (entries.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxxl,
                        ),
                        child: Center(
                          child: Text(
                            ref.read(journalSearchQueryProvider).isEmpty
                                ? 'Nothing written yet. Tap + to start.'
                                : 'No entries match that search.',
                            style: texts.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          _JournalEntryCard(
                            entry: entries[i],
                            showReflection: i == 0,
                          ),
                          if (i != entries.length - 1)
                            const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Text(
                    'Could not load your journal.',
                    style: texts.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JournalEntryCard extends StatelessWidget {
  const _JournalEntryCard({required this.entry, required this.showReflection});

  final JournalEntry entry;
  final bool showReflection;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _relativeDay(entry.createdAt),
                style: context.texts.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: .4,
                  color: palette.muted,
                ),
              ),
              if (entry.moodLabel != null) ...[
                const Spacer(),
                EmotionBadge(
                  emotion: _emotionForLabel(entry.moodLabel),
                  label: entry.moodLabel,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entry.title != null && entry.title!.isNotEmpty) ...[
            Text(
              entry.title!,
              style: context.texts.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(entry.content, style: context.texts.bodyMedium),
          if (showReflection) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.indigo.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                'Carely: ${_reflectionPrompt()}',
                style: context.texts.bodyMedium?.copyWith(
                  color: palette.indigo,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JournalComposerSheet extends ConsumerStatefulWidget {
  const _JournalComposerSheet();

  @override
  ConsumerState<_JournalComposerSheet> createState() =>
      _JournalComposerSheetState();
}

class _JournalComposerSheetState extends ConsumerState<_JournalComposerSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String? _selectedMood;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;

    final ok = await ref
        .read(journalComposeControllerProvider.notifier)
        .save(
          title: _titleController.text.trim(),
          content: content,
          moodLabel: _selectedMood,
        );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
    } else {
      final error = ref.read(journalComposeControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (error ?? '').toLowerCase().contains('401')
                ? 'Please sign in again to save this.'
                : 'Could not save that just now. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      journalComposeControllerProvider.select((state) => state.isLoading),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('New entry', style: context.texts.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Title (optional)'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _contentController,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: "What's on your mind...",
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final label in kMoodLabelScores.keys)
                  SelectableChip(
                    label: label,
                    selected: _selectedMood == label,
                    onTap: () => setState(
                      () => _selectedMood = _selectedMood == label
                          ? null
                          : label,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            GradientButton(
              onPressed: isLoading ? null : _save,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save entry'),
            ),
          ],
        ),
      ),
    );
  }
}
