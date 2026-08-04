import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/progress_ring.dart';
import 'models/relationship_insight.dart';
import 'relationship_provider.dart';

class RelationshipScreen extends ConsumerWidget {
  const RelationshipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final palette = context.palette;
    final insightAsync = ref.watch(relationshipInsightProvider);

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
                      child: Text(
                        'Relationship advice',
                        style: texts.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                insightAsync.when(
                  data: (insight) => _RelationshipBody(insight: insight),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxxl,
                    ),
                    child: Text(
                      'Could not load this right now.',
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

class _RelationshipBody extends StatelessWidget {
  const _RelationshipBody({required this.insight});

  final RelationshipInsight insight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = context.texts;
    final name = insight.personName;

    if (name == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          "Tell me about someone important to you, and I'll help you "
          'notice how things are going over time.',
          style: texts.bodyMedium,
        ),
      );
    }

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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (insight.healthScore != null)
                ProgressRing(
                  value: insight.healthScore! / 100,
                  size: 72,
                  strokeWidth: 6,
                  label: '${insight.healthScore}',
                )
              else
                const Icon(
                  Icons.favorite_border_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RELATIONSHIP HEALTH · ${name.toUpperCase()}',
                      style: texts.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: .85),
                        fontWeight: FontWeight.w700,
                        letterSpacing: .5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      insight.trendSummary ??
                          'Not enough recent mentions of $name yet to score '
                              'this.',
                      style: texts.bodyMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (insight.noticedPattern != null) ...[
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: palette.indigo.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: palette.indigo.withValues(alpha: .3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: palette.indigo,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'CARELY NOTICED',
                      style: texts.bodySmall?.copyWith(
                        color: palette.indigo,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(insight.noticedPattern!, style: texts.bodyMedium),
              ],
            ),
          ),
        ],
        if (insight.conversationOpeners.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('Try opening with', style: texts.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < insight.conversationOpeners.length; i++) ...[
            _OpenerCard(text: insight.conversationOpeners[i]),
            if (i != insight.conversationOpeners.length - 1)
              const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}

class _OpenerCard extends StatelessWidget {
  const _OpenerCard({required this.text});

  final String text;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied — paste it in chat whenever you’re ready.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      onTap: () => _copy(context),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '"$text"',
                style: context.texts.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Icon(Icons.copy_rounded, color: palette.muted, size: 16),
          ],
        ),
      ),
    );
  }
}
