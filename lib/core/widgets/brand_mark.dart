import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The spark mark used on onboarding, login and register — the full
/// indigo → violet → teal brand gradient with a soft glow, so it reads as
/// crafted rather than a wireframe placeholder. One widget, one size
/// parameter, so the three screens stay visually related.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final haloSize = size * 1.6;

    return ExcludeSemantics(
      child: SizedBox(
        width: haloSize,
        height: haloSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: haloSize,
              height: haloSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    palette.violet.withValues(alpha: .16),
                    palette.violet.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette.brandGradient,
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.violet.withValues(alpha: .38),
                    blurRadius: size * 0.4,
                    offset: Offset(0, size * 0.14),
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: size * 0.4,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
