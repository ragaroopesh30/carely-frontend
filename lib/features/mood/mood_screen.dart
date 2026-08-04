import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/selectable_chip.dart';
import 'models/mood_entry.dart';
import 'mood_provider.dart';
import 'mood_utils.dart';
import 'widgets/mood_trend_chart.dart';

/// Maps a quick-pick mood label to the 1-10 intensity score the backend
/// requires. Defined once here so every part of the app that logs a mood
/// this way agrees on what "Calm" or "Anxious" numerically means — the
/// backend itself has no fixed label taxonomy, just a free-text label and
/// a required score.
const Map<String, int> kMoodLabelScores = {
  'Calm': 8,
  'Joyful': 9,
  'Anxious': 3,
  'Low': 2,
  'Frustrated': 3,
};

class MoodScreen extends ConsumerStatefulWidget {
  const MoodScreen({super.key});

  @override
  ConsumerState<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends ConsumerState<MoodScreen> {
  final _noteController = TextEditingController();
  String? _selectedLabel;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final label = _selectedLabel;
    if (label == null) return;

    final ok = await ref
        .read(moodLogControllerProvider.notifier)
        .logMood(
          score: kMoodLabelScores[label]!,
          label: label,
          note: _noteController.text.trim(),
        );

    if (!mounted) return;

    if (ok) {
      _noteController.clear();
      setState(() => _selectedLabel = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged. Thanks for checking in.')),
      );
    } else {
      final error = ref.read(moodLogControllerProvider).error;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyError(error))));
    }
  }

  String _friendlyError(String? error) {
    final raw = error?.toLowerCase() ?? '';
    if (raw.contains('401') || raw.contains('unauthorized')) {
      return 'Please sign in again to log your mood.';
    }
    return 'Could not log that just now. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final palette = context.palette;
    final logState = ref.watch(moodLogControllerProvider);
    final entriesAsync = ref.watch(moodCheckInsProvider);

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: PageWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxl,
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
                    Expanded(
                      child: Text('Mood tracker', style: texts.headlineSmall),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('How are you, today?', style: texts.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final label in kMoodLabelScores.keys)
                      SelectableChip(
                        label: label,
                        selected: _selectedLabel == label,
                        onTap: () => setState(() => _selectedLabel = label),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _noteController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "Anything behind today's mood?",
                  ),
                ),
                if (_selectedLabel != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  GradientButton(
                    onPressed: logState.isLoading ? null : _submit,
                    child: logState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('Log "$_selectedLabel"'),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                entriesAsync.when(
                  data: (entries) {
                    final byDay = lastMoodPerDay(entries);
                    final streak = currentMoodStreak(entries);
                    final trend = moodTrend(entries);
                    final recent = sortedMoodDescending(
                      entries,
                    ).take(8).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('This week', style: texts.titleLarge),
                            ),
                            if (trend != null) _TrendBadge(trend: trend),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: palette.border),
                          ),
                          child: MoodTrendChart(entries: byDay),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: palette.warning,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              streak == 0
                                  ? 'No streak yet'
                                  : '$streak day${streak == 1 ? '' : 's'} in a row',
                              style: texts.bodyMedium,
                            ),
                          ],
                        ),
                        if (recent.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxl),
                          Text('Recent check-ins', style: texts.titleLarge),
                          const SizedBox(height: AppSpacing.md),
                          for (final entry in recent) ...[
                            _CheckInRow(entry: entry),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ],
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Text(
                    'Could not load your mood history.',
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

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.trend});

  final MoodTrend trend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final (label, color) = switch (trend) {
      MoodTrend.calmer => ('Trending calmer', palette.violet),
      MoodTrend.rougher => ('A harder week', palette.warning),
      MoodTrend.steady => ('Holding steady', palette.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: context.texts.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _CheckInRow extends StatelessWidget {
  const _CheckInRow({required this.entry});

  final MoodEntry entry;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label ?? 'Mood logged',
                  style: context.texts.titleMedium,
                ),
                if (entry.note != null && entry.note!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(entry.note!, style: context.texts.bodySmall),
                ],
              ],
            ),
          ),
          Text(
            DateFormat.MMMd().add_jm().format(entry.createdAt),
            style: context.texts.bodySmall,
          ),
        ],
      ),
    );
  }
}
