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
          begin: const Offset(0, .12),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  void _continue() {
    // Someone already signed in on this device goes straight home.
    final route = AuthService().isSignedIn ? '/home' : '/login';
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;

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
                  _stagger(0, const _BreathingMark()),
                  const SizedBox(height: AppSpacing.xxl),
                  _stagger(
                    1,
                    Text(
                      'A place to be known',
                      style: texts.displaySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _stagger(
                    2,
                    Text(
                      'Carely remembers the little things, checks in gently, '
                      'and stays with the parts of life that matter to you.',
                      style: texts.bodyLarge?.copyWith(
                        color: context.isDark
                            ? const Color(0xFF9DB0A3)
                            : AppColors.inkMuted,
                        fontSize: 17,
                      ),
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
                          child: const Text('I already have an account'),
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

/// A slow, calm pulse — sets the tone for the app before a word is read.
class _BreathingMark extends StatefulWidget {
  const _BreathingMark();

  @override
  State<_BreathingMark> createState() => _BreathingMarkState();
}

class _BreathingMarkState extends State<_BreathingMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, child) {
          final t = still ? 0.5 : _breath.value;
          return SizedBox(
            width: 116,
            height: 116,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer halo expands and fades as it grows.
                Container(
                  width: 84 + t * 32,
                  height: 84 + t * 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: .18 - t * .12),
                  ),
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.deepGreenSoft],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: .3),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
