import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/widgets/app_backdrop.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Staggered fade+rise so the page settles in rather than snapping on.
  Widget _stagger(int index, Widget child) {
    final start = (index * 0.12).clamp(0.0, 0.8);
    final animation = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOut),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  void _continue() {
    // Someone already signed in on this device goes straight home; a new
    // face starts an account instead of landing on the sign-in form.
    final route = AuthService().isSignedIn ? '/home' : '/register';
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final palette = context.palette;

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),
                  _stagger(0, const _BrandMark()),
                  const SizedBox(height: AppSpacing.xxl),
                  _stagger(
                    1,
                    Text('A place to be known', style: texts.displaySmall),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _stagger(
                    2,
                    Text(
                      'Carely remembers the little things, checks in gently, '
                      'and stays with the parts of life that matter to you.',
                      style: texts.bodyLarge?.copyWith(fontSize: 17),
                    ),
                  ),
                  const Spacer(flex: 3),
                  _stagger(
                    3,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: _continue,
                          child: const Text('Begin with Carely'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/login'),
                          child: Text(
                            'I already have an account',
                            style: TextStyle(color: palette.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet, static glow behind the brand icon — presence without motion.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final accent = context.palette.accent;

    return ExcludeSemantics(
      child: SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: .1),
              ),
            ),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: .16),
                border: Border.all(color: accent.withValues(alpha: .35)),
              ),
              child: Icon(Icons.spa_rounded, size: 32, color: accent),
            ),
          ],
        ),
      ),
    );
  }
}
