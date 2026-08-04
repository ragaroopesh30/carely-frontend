import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A frosted-glass panel — used sparingly, for chrome that floats over
/// scrolling content (a header, a composer bar), not for every card. That
/// restraint is what keeps it reading as premium rather than decorative.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.border,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Which edges get a hairline border — floating chrome usually wants only
  /// the edge that meets the content it's separating from.
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.background.withValues(
              alpha: context.isDark ? .62 : .72,
            ),
            border: border ?? Border.all(color: Colors.transparent),
          ),
          child: child,
        ),
      ),
    );
  }
}
