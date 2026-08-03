import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/hover_lift.dart';

class HomeScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final texts = context.texts;
    final name = AuthService().getFirstName();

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
                          fontSize: 25,
                          letterSpacing: -1,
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
                            color: context.isDark
                                ? AppColors.darkSurfaceMuted
                                : AppColors.surfaceAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: context.isDark
                                ? AppColors.pulse
                                : AppColors.deepGreen,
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
                  style: texts.bodyLarge?.copyWith(
                    color: context.isDark
                        ? const Color(0xFF9DB0A3)
                        : AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                _CheckInCard(onTap: () => _openCarely(context)),
                const SizedBox(height: AppSpacing.xxl),
                Text('Things I’m holding onto', style: texts.titleLarge),
                const SizedBox(height: AppSpacing.md),
                const _MemoryCard(
                  icon: Icons.flag_outlined,
                  title: 'Your next step',
                  detail: 'Make space for your gym routine this week.',
                ),
                const SizedBox(height: AppSpacing.sm),
                const _MemoryCard(
                  icon: Icons.favorite_border_rounded,
                  title: 'A gentle reminder',
                  detail: 'You wanted to call your mom when things felt calmer.',
                ),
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

class _CheckInCard extends StatefulWidget {
  const _CheckInCard({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends State<_CheckInCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return HoverLift(
      onTap: widget.onTap,
      borderRadius: AppRadius.xl,
      semanticLabel: 'A quiet check-in. How are you, really? Talk with Carely.',
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.deepGreen, AppColors.deepGreenSoft],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'A quiet check-in',
                    style: context.texts.titleMedium?.copyWith(
                      color: AppColors.onGreenMuted,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _breath,
                  builder: (_, child) => Transform.scale(
                    scale: still ? 1 : 0.9 + _breath.value * .14,
                    child: child,
                  ),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.pulse,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'How are you, really?',
              style: context.texts.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'There is no right way to answer.',
              style: context.texts.bodyLarge?.copyWith(
                color: AppColors.onGreenBright,
                fontSize: 15,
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.isDark
            ? AppColors.darkSurface.withValues(alpha: .7)
            : AppColors.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.isDark
                  ? AppColors.darkSurfaceMuted
                  : AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 19),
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
          color: context.isDark
              ? AppColors.darkSurface.withValues(alpha: .7)
              : AppColors.surface.withValues(alpha: .8),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: context.isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Write what is on your mind',
                style: context.texts.titleMedium,
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
