import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The soft, slowly drifting gradient every Carely screen sits on.
///
/// Set [animated] to false for screens where a moving background would compete
/// with the content (forms, for example).
class AppBackdrop extends StatefulWidget {
  const AppBackdrop({super.key, required this.child, this.animated = true});

  final Widget child;
  final bool animated;

  @override
  State<AppBackdrop> createState() => _AppBackdropState();
}

class _AppBackdropState extends State<AppBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animated) _motion.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(AppBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated && !_motion.isAnimating) {
      _motion.repeat(reverse: true);
    } else if (!widget.animated && _motion.isAnimating) {
      _motion.stop();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final colors = dark
        ? const [
            AppColors.darkBackground,
            AppColors.darkSurface,
            AppColors.darkBackground,
          ]
        : const [AppColors.cream, AppColors.creamTint, AppColors.cream];

    // Respect the OS "reduce motion" setting — a drifting background is exactly
    // the kind of ambient animation that switch exists to turn off.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (!widget.animated || reduceMotion) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _motion,
      builder: (_, child) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-.8 + _motion.value * .25, -1),
            end: const Alignment(.8, 1),
            colors: colors,
          ),
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Centres and width-caps page content so screens stay readable on web and
/// tablet instead of stretching to the full window width.
class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
