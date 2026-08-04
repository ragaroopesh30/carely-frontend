import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A row of small rounded squares — one per unit, filled in as they're
/// completed. Reads better than a percentage bar when the count itself is
/// the point (5 of 7 days, 3 of 5 steps) rather than an abstract fraction.
class HabitDotTrack extends StatelessWidget {
  const HabitDotTrack({
    super.key,
    required this.total,
    required this.completed,
    this.dotSize = 16,
  });

  final int total;
  final int completed;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: List.generate(total, (i) {
        final done = i < completed;
        return Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(dotSize * 0.32),
            color: done ? palette.teal : palette.surfaceMuted,
          ),
        );
      }),
    );
  }
}
