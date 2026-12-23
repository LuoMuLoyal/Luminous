import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/habit/progress_ring.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/day_arc/day_arc.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/day_arc/math.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/notice_content_card.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_forui_app.dart';

void main() {
  test('DayArcMath clamps, sorts and stacks overlapping doses', () {
    expect(DayArcMath.fractionForTime(DateTime(2026, 6, 18, 2)), 0);
    expect(DayArcMath.fractionForTime(DateTime(2026, 6, 18, 14)), 0.5);
    expect(DayArcMath.fractionForMinutes(1440), 1);

    final marks = DayArcMath.marksFor([
      DayArcDose(
        identityKey: 'b',
        medicationName: 'B',
        scheduledAt: DateTime(2026, 6, 18, 8),
        state: DayArcMarkState.taken,
      ),
      DayArcDose(
        identityKey: 'a',
        medicationName: 'A',
        scheduledAt: DateTime(2026, 6, 18, 8),
        state: DayArcMarkState.upcoming,
      ),
    ]);
    expect(marks.map((mark) => mark.dose.identityKey), ['a', 'b']);
    expect(marks.map((mark) => mark.radialOffset), {-3, 3});
  });

  testWidgets('HabitProgressRing renders progress and completed check', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(
          body: HabitProgressRing(
            value: 1,
            color: Color(0xFF2F80ED),
            trackColor: Color(0x332F80ED),
            completed: true,
            semanticsLabel: 'Drink water habit',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Drink water habit'), findsOneWidget);
  });

  testWidgets('DayArc renders scheduled doses and reports taps', (
    tester,
  ) async {
    DayArcDose? tapped;
    final now = DateTime(2026, 6, 18, 10);
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: DayArc(
            selectedDay: DateTime(2026, 6, 18),
            now: now,
            doses: [
              DayArcDose(
                identityKey: 'morning',
                medicationName: 'A',
                scheduledAt: DateTime(2026, 6, 18, 8),
                state: DayArcMarkState.taken,
              ),
            ],
            onDoseTap: (dose) => tapped = dose,
            semanticsLabel: 'Dose day arc: 1 of 1 taken',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Dose day arc: 1 of 1 taken'), findsOneWidget);
    final point = DayArcGeometry.forSize(
      const Size(800, 96),
    ).pointAt(0.2, false);
    await tester.tapAt(point);
    await tester.pump();
    expect(tapped?.identityKey, 'morning');
  });

  testWidgets('NoticeContentCard renders copy and acknowledges', (
    tester,
  ) async {
    var acknowledged = false;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: NoticeContentCard(
              title: 'Privacy notice',
              paragraphs: const ['Paragraph one.', 'Paragraph two.'],
              acknowledgeLabel: 'Continue',
              onAcknowledge: () => acknowledged = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Privacy notice'), findsOneWidget);
    expect(find.text('Paragraph one.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-acknowledge')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(acknowledged, isTrue);
  });
}
