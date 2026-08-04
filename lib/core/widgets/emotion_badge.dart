import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The handful of tones Carely's badges recognise. Kept small and
/// unopinionated about clinical accuracy — this is a gentle at-a-glance
/// label, not a diagnosis.
enum Emotion { calm, anxious, joyful, low }

/// A small, colour-coded pill for a detected or logged mood. Not wired to
/// live data yet — nothing in the app currently classifies emotion — but
/// ready for the day a message or a check-in carries one.
class EmotionBadge extends StatelessWidget {
  const EmotionBadge({super.key, required this.emotion, this.label});

  final Emotion emotion;

  /// Overrides the default title-case name of [emotion].
  final String? label;

  Color _color(AppPalette palette) {
    switch (emotion) {
      case Emotion.calm:
        return palette.teal;
      case Emotion.anxious:
        return palette.warning;
      case Emotion.joyful:
        return palette.violet;
      case Emotion.low:
        return palette.muted;
    }
  }

  String get _defaultLabel {
    switch (emotion) {
      case Emotion.calm:
        return 'Calm';
      case Emotion.anxious:
        return 'Anxious';
      case Emotion.joyful:
        return 'Joyful';
      case Emotion.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _color(palette);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label ?? _defaultLabel,
        style: context.texts.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }
}
