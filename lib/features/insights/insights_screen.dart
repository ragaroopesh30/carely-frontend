import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import 'insight_provider.dart';
import 'models/weekly_insight.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final palette = context.palette;
    final insightAsync = ref.watch(weeklyInsightProvider);

    return Scaffold(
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
                    Expanded(
                      child: Text('Weekly insight', style: texts.headlineSmall),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                insightAsync.when(
                  data: (insight) => _InsightBody(insight: insight),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxxl,
                    ),
                    child: Text(
                      'Could not load your weekly insight.',
                      style: texts.bodyMedium,
                    ),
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

class _InsightBody extends StatelessWidget {
  const _InsightBody({required this.insight});

  final WeeklyInsight insight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = context.texts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette.brandGradient,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.violet.withValues(alpha: .3),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "CARELY'S SUMMARY",
                style: texts.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: .85),
                  fontWeight: FontWeight.w700,
                  letterSpacing: .6,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                insight.summary,
                style: texts.bodyLarge?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Avg. mood',
                value: insight.dominantMoodLabel ?? '—',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                label: 'Check-ins',
                value: '${insight.checkIns}/${insight.checkInsTotal}',
              ),
            ),
          ],
        ),
        if (insight.topThemes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('Top themes', style: texts.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < insight.topThemes.length; i++) ...[
            _ThemeBar(theme: insight.topThemes[i]),
            if (i != insight.topThemes.length - 1)
              const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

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
          Text(
            label,
            style: context.texts.bodySmall?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: context.texts.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeBar extends StatelessWidget {
  const _ThemeBar({required this.theme});

  final ThemeWeight theme;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(theme.label, style: context.texts.bodyMedium),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: theme.weight.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: palette.surfaceMuted,
            valueColor: AlwaysStoppedAnimation(palette.indigo),
          ),
        ),
      ],
    );
  }
}
