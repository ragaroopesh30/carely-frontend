import 'package:carely/core/widgets/habit_dot_track.dart';
import 'package:carely/core/widgets/progress_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ProgressRing renders at a mid-range value', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(child: Center(child: ProgressRing(value: 0.6))),
      ),
    );
    expect(find.byType(ProgressRing), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('HabitDotTrack renders one dot per step', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(
          child: Center(child: HabitDotTrack(total: 5, completed: 3)),
        ),
      ),
    );
    expect(find.byType(Container), findsNWidgets(5));
  });
}
