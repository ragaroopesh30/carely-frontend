import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The quiet backdrop every Carely screen sits on: the page ground plus two
/// soft, static washes of violet and teal in opposite corners — just enough
/// of the brand gradient to feel alive without ever drifting or looping.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final washAlpha = context.isDark ? .16 : .10;

    return DecoratedBox(
      decoration: BoxDecoration(color: palette.background),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1.1, -1.05),
                  radius: 1.1,
                  colors: [
                    palette.violet.withValues(alpha: washAlpha),
                    palette.violet.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.1, 1.15),
                  radius: 1.1,
                  colors: [
                    palette.teal.withValues(alpha: washAlpha),
                    palette.teal.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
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
