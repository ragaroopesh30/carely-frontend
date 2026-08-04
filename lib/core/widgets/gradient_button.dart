import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The primary call-to-action across the app: the indigo → violet → teal
/// brand gradient, white label, soft tinted shadow. Reserved for the one
/// action a screen most wants taken — everything else stays a flat
/// [TextButton] or outlined control so this doesn't lose its meaning.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : .45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.brandGradient,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: palette.violet.withValues(alpha: .38),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              height: 54,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: DefaultTextStyle.merge(
                style:
                    context.texts.labelLarge?.copyWith(color: Colors.white) ??
                    const TextStyle(color: Colors.white),
                child: IconTheme.merge(
                  data: const IconThemeData(color: Colors.white, size: 20),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
