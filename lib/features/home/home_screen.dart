import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/brand_avatar.dart';
import '../../core/widgets/habit_dot_track.dart';
import '../../core/widgets/hover_lift.dart';
import '../../core/widgets/progress_ring.dart';
import '../goals/goal_provider.dart';
import '../goals/models/goal_progress.dart';
import '../memory/memory_provider.dart';
import '../mood/models/mood_entry.dart';
import '../mood/mood_provider.dart';
import '../mood/mood_utils.dart';

/// Shown in place of a goal card when there is nothing pinned yet — picks a
/// different line each day rather than always leading with the same one.
const _goalMotivationLines = [
  'Small goals, followed through, add up to a different life. What is one you are carrying right now?',
  'You do not need the whole plan today, just the next honest step.',
  'The goals that matter are rarely the loud ones. What is quietly on your mind?',
  'Progress does not have to be big to be real. What is one thing you are working toward?',
  'Tell me a goal, even a small one, and I will help you hold onto it.',
];

String _goalMotivationLine() {
  final now = DateTime.now();
  final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
  return _goalMotivationLines[dayOfYear % _goalMotivationLines.length];
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// "Good morning" / "afternoon" / "evening" — the old copy said evening at
  /// every hour of the day.
  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 5) return 'Still awake,';
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  Future<void> _openCarely(BuildContext context) async {
    if (!AuthService().isSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please sign in so Carely can remember your conversations.',
          ),
        ),
      );
      Navigator.pushNamed(context, '/login');
      return;
    }
    Navigator.pushNamed(context, '/chat');
  }

  Future<void> _openProfile(BuildContext context) async {
    final auth = AuthService();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                auth.getDisplayName() ?? 'Your space',
                style: sheetContext.texts.headlineSmall,
              ),
              if (auth.getEmail() != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(auth.getEmail()!, style: sheetContext.texts.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.xl),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Sign out'),
                onTap: () async {
                  await auth.logout();
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final name = AuthService().getFirstName();
    // Silently empty on loading/error — a placeholder or a fetch error is
    // not something to greet someone with on the way in.
    final goals = ref.watch(goalProgressProvider).asData?.value ?? const [];
    final specialDates =
        ref.watch(specialDatesProvider).asData?.value ?? const [];
    final fondMemories =
        ref.watch(fondMemoriesProvider).asData?.value ?? const [];
    final moodEntries = ref.watch(moodCheckInsProvider).asData?.value;
    final goalsWithSteps = goals.where((goal) => goal.hasSteps).toList();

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
                    Expanded(
                      child: Text(
                        'carely',
                        style: texts.headlineSmall?.copyWith(
                          fontSize: 24,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                    HoverLift(
                      onTap: () => _openProfile(context),
                      borderRadius: AppRadius.pill,
                      semanticLabel: 'Your space',
                      child: Tooltip(
                        message: 'Your space',
                        child: BrandAvatar(size: 42, label: name),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxxl),
                Text(_greeting(DateTime.now()), style: texts.titleLarge),
                Text(
                  name ?? 'friend',
                  style: texts.displaySmall,
                  // Long names shrink instead of overflowing the row.
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'You have carried a lot this week. We do not have to solve '
                  'it all tonight.',
                  style: texts.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.xxl),
                _CheckInCard(onTap: () => _openCarely(context)),

                // 0. Mood — a real, backed daily pulse, not a decoration.
                const SizedBox(height: AppSpacing.xxl),
                Text('Mood', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                _MoodEntryCard(entries: moodEntries),
                const SizedBox(height: AppSpacing.sm),
                _QuickCheckInRow(
                  onTap: () => Navigator.pushNamed(context, '/check-in'),
                ),

                // 1. Goals — what they have told Carely they are working on.
                const SizedBox(height: AppSpacing.xxl),
                Text('Goals', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                if (goals.isNotEmpty)
                  for (var i = 0; i < goals.length; i++) ...[
                    _MemoryCard(
                      icon: Icons.flag_outlined,
                      title: goals[i].title,
                      detail: goals[i].content,
                    ),
                    if (i != goals.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ]
                else
                  _GoalsEmptyState(onTap: () => _openCarely(context)),

                // 2. Progress — how far along each goal actually is.
                const SizedBox(height: AppSpacing.xxl),
                Text('Progress', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                if (goalsWithSteps.isNotEmpty)
                  for (var i = 0; i < goalsWithSteps.length; i++) ...[
                    _ProgressCard(goal: goalsWithSteps[i]),
                    if (i != goalsWithSteps.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ]
                else
                  const _ProgressEmptyState(),

                // 3. Special dates — highlighted, not buried in the rest.
                if (specialDates.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Text('Special dates', style: texts.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < specialDates.length; i++) ...[
                    _HighlightCard(
                      icon:
                          (specialDates[i].title ?? '').toLowerCase().contains(
                            'birth',
                          )
                          ? Icons.cake_outlined
                          : Icons.favorite_rounded,
                      title: specialDates[i].title ?? 'Special date',
                      detail: specialDates[i].content,
                    ),
                    if (i != specialDates.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],

                // 4. Fond memories — sentimental moments, not facts.
                if (fondMemories.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Text('Memories', style: texts.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < fondMemories.length; i++) ...[
                    _HighlightCard(
                      icon: Icons.auto_awesome_rounded,
                      title: 'A memory you shared',
                      detail: fondMemories[i].content,
                    ),
                    if (i != fondMemories.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],

                const SizedBox(height: AppSpacing.xxl),
                Text('A small place to start', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                _WriteRow(onTap: () => _openCarely(context)),
                const SizedBox(height: AppSpacing.sm),
                _NavRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Open your journal',
                  onTap: () => Navigator.pushNamed(context, '/journal'),
                ),
                const SizedBox(height: AppSpacing.sm),
                _NavRow(
                  icon: Icons.insights_rounded,
                  label: 'See your weekly insight',
                  onTap: () => Navigator.pushNamed(context, '/insights'),
                ),
                const SizedBox(height: AppSpacing.sm),
                _NavRow(
                  icon: Icons.favorite_border_rounded,
                  label: 'Relationship advice',
                  onTap: () => Navigator.pushNamed(context, '/relationships'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  const _CheckInCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HoverLift(
      onTap: onTap,
      borderRadius: AppRadius.xl,
      semanticLabel: 'A quiet check-in. How are you, really? Talk with Carely.',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.brandGradient,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.violet.withValues(alpha: .35),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .18),
              ),
              child: const Icon(
                Icons.self_improvement_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A quiet check-in',
                    style: context.texts.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: .85),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'How are you, really?',
                    style: context.texts.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'There is no right way to answer.',
                    style: context.texts.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Text(
                        'Talk with Carely',
                        style: context.texts.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A real summary of logged moods — the latest label and the current
/// streak, both computed from actual check-ins — or a prompt to log the
/// first one. Always taps through to the full [MoodScreen].
class _MoodEntryCard extends StatelessWidget {
  const _MoodEntryCard({required this.entries});

  /// Null while still loading or on error; empty once loaded with nothing
  /// logged yet.
  final List<MoodEntry>? entries;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final list = entries;

    if (list == null || list.isEmpty) {
      return HoverLift(
        onTap: () => Navigator.pushNamed(context, '/mood'),
        borderRadius: AppRadius.md,
        semanticLabel: 'Track your mood',
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: palette.violet.withValues(alpha: .3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: palette.violet.withValues(alpha: .14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_border_rounded,
                  color: palette.violet,
                  size: 19,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'A quick log of how you have been feeling — tap to start.',
                  style: context.texts.bodyMedium?.copyWith(
                    color: palette.heading,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final latest = sortedMoodDescending(list).first;
    final streak = currentMoodStreak(list);

    return HoverLift(
      onTap: () => Navigator.pushNamed(context, '/mood'),
      borderRadius: AppRadius.md,
      semanticLabel: 'Mood: ${latest.label ?? 'logged'}. See your trend.',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: palette.violet.withValues(alpha: .14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_rounded,
                color: palette.violet,
                size: 19,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last logged: ${latest.label ?? 'a mood'}',
                    style: context.texts.titleMedium,
                  ),
                  if (streak > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$streak day${streak == 1 ? '' : 's'} in a row',
                      style: context.texts.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: palette.violet, size: 20),
          ],
        ),
      ),
    );
  }
}

class _GoalsEmptyState extends StatelessWidget {
  const _GoalsEmptyState({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HoverLift(
      onTap: onTap,
      borderRadius: AppRadius.md,
      semanticLabel: 'Share a goal with Carely',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.accent.withValues(alpha: .3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: .14),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.flag_outlined, color: palette.accent, size: 19),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                _goalMotivationLine(),
                style: context.texts.bodyMedium?.copyWith(
                  color: palette.heading,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.goal});

  final GoalProgress goal;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fraction = goal.totalSteps == 0
        ? 0.0
        : goal.completedSteps / goal.totalSteps;

    // A dot per step reads better than an abstract bar while the count is
    // small enough to see at a glance; a longer goal falls back to a bar.
    final showDots = goal.totalSteps <= 10;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProgressRing(value: fraction, size: 40, strokeWidth: 4),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: context.texts.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${goal.completedSteps} of ${goal.totalSteps} '
                      '${goal.totalSteps == 1 ? 'step' : 'steps'}',
                      style: context.texts.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (showDots)
            HabitDotTrack(
              total: goal.totalSteps,
              completed: goal.completedSteps,
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: palette.surfaceMuted,
                valueColor: AlwaysStoppedAnimation(palette.teal),
              ),
            ),
          if (goal.nextStep != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Next: ${goal.nextStep}',
              style: context.texts.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressEmptyState extends StatelessWidget {
  const _ProgressEmptyState();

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
      child: Text(
        'No progress tracked yet. As you check in on a goal, I will keep '
        'count here.',
        style: context.texts.bodyMedium,
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.violet.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.violet.withValues(alpha: .4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: palette.violet.withValues(alpha: .18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: palette.violet, size: 19),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: palette.violet,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(detail, style: context.texts.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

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
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: palette.accent, size: 19),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(detail, style: context.texts.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCheckInRow extends StatelessWidget {
  const _QuickCheckInRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HoverLift(
      onTap: onTap,
      semanticLabel: 'Quick energy check-in',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: palette.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, color: palette.indigo, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Quick energy check-in',
                style: context.texts.bodyMedium,
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: palette.indigo,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _WriteRow extends StatelessWidget {
  const _WriteRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HoverLift(
      onTap: onTap,
      semanticLabel: 'Write what is on your mind',
      child: Container(
        // Padding rather than a fixed height, so the row grows with the
        // system text size instead of clipping.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Icon(Icons.edit_outlined, color: palette.accent, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Write what is on your mind',
                style: context.texts.titleMedium,
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: palette.accent, size: 20),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return HoverLift(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: palette.accent, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(label, style: context.texts.titleMedium)),
            Icon(Icons.arrow_forward_rounded, color: palette.accent, size: 20),
          ],
        ),
      ),
    );
  }
}
