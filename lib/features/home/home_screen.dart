import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/hover_lift.dart';
import '../memory/memory_provider.dart';
import '../reminders/reminder_provider.dart';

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
    final palette = context.palette;
    final name = AuthService().getFirstName();
    // Silently empty on loading/error — a placeholder or a fetch error is
    // not something to greet someone with on the way in.
    final goals = ref.watch(goalMemoriesProvider).asData?.value ?? const [];
    final reminder = ref.watch(nextReminderProvider).asData?.value;

    final holdingOntoCards = <Widget>[
      for (final goal in goals)
        _MemoryCard(
          icon: Icons.flag_outlined,
          title: goal.title ?? 'Goal',
          detail: goal.content,
        ),
      if (reminder != null)
        _MemoryCard(
          icon: Icons.favorite_border_rounded,
          title: 'A gentle reminder',
          detail: reminder.title,
        ),
    ];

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
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: palette.surfaceMuted,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.border),
                          ),
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: palette.heading,
                          ),
                        ),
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
                const SizedBox(height: AppSpacing.xxl),
                Text('Things I’m holding onto', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                if (holdingOntoCards.isNotEmpty)
                  for (var i = 0; i < holdingOntoCards.length; i++) ...[
                    holdingOntoCards[i],
                    if (i != holdingOntoCards.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ]
                else
                  _GoalsEmptyState(onTap: () => _openCarely(context)),
                const SizedBox(height: AppSpacing.xxl),
                Text('A small place to start', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                _WriteRow(onTap: () => _openCarely(context)),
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
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: palette.accent.withValues(alpha: .3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.accent.withValues(alpha: .14),
              ),
              child: Icon(
                Icons.self_improvement_rounded,
                color: palette.accent,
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
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'How are you, really?',
                    style: context.texts.headlineSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'There is no right way to answer.',
                    style: context.texts.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Text(
                        'Talk with Carely',
                        style: context.texts.titleMedium?.copyWith(
                          color: palette.accent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: palette.accent,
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
