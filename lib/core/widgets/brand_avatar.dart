import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The gradient circle used for Carely's own presence (chat header) and for
/// a signed-in person's initial (profile button) — one component so both
/// stay visually related instead of drifting apart over time.
class BrandAvatar extends StatelessWidget {
  const BrandAvatar({
    super.key,
    this.size = 40,
    this.label,
    this.icon = Icons.person_outline_rounded,
  });

  final double size;

  /// Shown as an uppercase initial when set. Takes precedence over [icon].
  final String? label;

  /// Falls back to this icon when [label] is null or empty.
  final IconData icon;

  const BrandAvatar.carely({super.key, this.size = 34})
    : label = null,
      icon = Icons.auto_awesome_rounded;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final initial = label?.trim();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.brandGradient,
        ),
      ),
      alignment: Alignment.center,
      child: initial != null && initial.isNotEmpty
          ? Text(
              initial[0].toUpperCase(),
              style: context.texts.titleMedium?.copyWith(
                color: Colors.white,
                fontSize: size * 0.4,
              ),
            )
          : Icon(icon, color: Colors.white, size: size * 0.46),
    );
  }
}
