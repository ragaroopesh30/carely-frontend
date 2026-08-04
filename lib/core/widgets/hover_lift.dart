import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Lifts its child slightly on hover / press.
///
/// The shadow is drawn with the same [borderRadius] as the child so it hugs
/// rounded cards instead of leaking a rectangular halo behind them. Kept
/// deliberately subtle — a quiet nudge, not a bounce.
class HoverLift extends StatefulWidget {
  const HoverLift({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = AppRadius.md,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final String? semanticLabel;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hovering = false;
  bool _pressed = false;

  bool get _interactive => widget.onTap != null;
  bool get _raised => _interactive && (_hovering || _pressed);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final shadowColor = context.isDark ? Colors.black : context.palette.indigo;

    Widget content = AnimatedScale(
      scale: _pressed
          ? 0.99
          : _raised
          ? 1.008
          : 1,
      duration: AppLayout.fast,
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: AppLayout.fast,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: _raised
              ? [
                  BoxShadow(
                    color: shadowColor.withValues(alpha: .18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: widget.child,
      ),
    );

    if (!_interactive) {
      return Semantics(label: widget.semanticLabel, child: content);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Semantics(
        button: true,
        label: widget.semanticLabel,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: content,
        ),
      ),
    );
  }
}
