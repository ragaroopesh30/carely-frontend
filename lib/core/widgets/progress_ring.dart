import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A circular progress indicator with the brand gradient stroke and a value
/// centred inside — used anywhere a fraction is the point (a goal's steps,
/// a score), rather than a bar, which reads better for continuous totals.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 44,
    this.strokeWidth = 5,
    this.label,
  });

  /// 0.0–1.0.
  final double value;
  final double size;
  final double strokeWidth;

  /// Centred text — defaults to a rounded percentage.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final clamped = value.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              value: clamped,
              strokeWidth: strokeWidth,
              trackColor: palette.surfaceMuted,
              gradientColors: [palette.indigo, palette.teal],
            ),
          ),
          Text(
            label ?? '${(clamped * 100).round()}',
            style: context.texts.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: palette.heading,
              fontSize: size * 0.26,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.strokeWidth,
    required this.trackColor,
    required this.gradientColors,
  });

  final double value;
  final double strokeWidth;
  final Color trackColor;
  final List<Color> gradientColors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(strokeWidth / 2);

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    if (value <= 0) return;

    const startAngle = -math.pi / 2;
    final sweep = value * math.pi * 2;
    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: gradientColors,
        startAngle: 0,
        endAngle: sweep,
        transform: const GradientRotation(startAngle),
      ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweep, false, progress);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.gradientColors != gradientColors;
  }
}
