import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../models/mood_entry.dart';

/// A small line chart of real logged scores — one point per day, most
/// recent last. Nothing here is interpolated or invented; days with no
/// check-in simply aren't plotted.
class MoodTrendChart extends StatelessWidget {
  const MoodTrendChart({super.key, required this.entries});

  /// Ascending by day, at most one entry per calendar day.
  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (entries.length < 2) {
      return SizedBox(
        height: 78,
        child: Center(
          child: Text(
            entries.isEmpty
                ? 'Log a mood to start your trend.'
                : 'One more day of check-ins will start the trend.',
            style: context.texts.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 70,
          child: CustomPaint(
            painter: _TrendPainter(
              entries: entries,
              lineColors: [palette.indigo, palette.teal],
              fillColor: palette.teal,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final entry in entries)
              Text(
                DateFormat.E().format(entry.createdAt),
                style: context.texts.bodySmall?.copyWith(fontSize: 10.5),
              ),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.entries,
    required this.lineColors,
    required this.fillColor,
  });

  final List<MoodEntry> entries;
  final List<Color> lineColors;
  final Color fillColor;

  // Backend scores run 1-10.
  double _normalize(int score) => 1 - ((score - 1) / 9).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 4.0;
    final usableHeight = size.height - inset * 2;
    final stepX = entries.length > 1 ? size.width / (entries.length - 1) : 0.0;

    final points = <Offset>[
      for (var i = 0; i < entries.length; i++)
        Offset(i * stepX, inset + _normalize(entries[i].score) * usableHeight),
    ];

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }

    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = fillColor.withValues(alpha: .08));

    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          colors: lineColors,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawCircle(points.last, 4, Paint()..color = lineColors.last);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.entries != entries;
}
