import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The quiet backdrop every Carely screen sits on: a single, static gradient
/// that reads as depth rather than motion — no drifting or looping here, so
/// the room feels settled instead of restless.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.background, palette.surface, palette.background],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: child,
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
