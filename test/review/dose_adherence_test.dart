import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/features/review/domain/services/dose_adherence.dart';
import 'package:luminous/features/review/presentation/components/catalog.dart';
import 'package:luminous/features/review/presentation/widgets/sections/overview/adherence/dose_adherence.dart';
import 'package:luminous/shared/domain/composition/surface.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_forui_app.dart';

DoseAdherenceDay _day(
  String date, {
  int taken = 0,
  int skipped = 0,
  int missed = 0,
}) {
  return DoseAdherenceDay(
    date: DateTime.parse(date),
    taken: taken,
    skipped: skipped,
    missed: missed,
  );
}

void main() {
  group('summarizeDoseAdherence', () {
    test('computes rolling 7-day and current-month rates', () {
      final now = DateTime(2026, 6, 10);
      final summary = summarizeDoseAdherence(
        currentMonthDays: [
          _day('2026-06-04', taken: 1), // outside last 7 days
          _day('2026-06-05', taken: 1, missed: 1),
          _day('2026-06-09', taken: 2, skipped: 1),
          _day('2026-06-10'), // no due outcomes
        ],
        previousMonthDays: [
          _day('2026-05-31', taken: 1),
          _day('2026-05-20', missed: 1), // outside window
        ],
        now: now,
      );

      expect(summary, isNotNull);
      expect(summary!.week.taken, 4);
      expect(summary.week.skipped, 1);
      expect(summary.week.missed, 1);
      expect(summary.week.due, 6);
      expect(summary.week.rate, closeTo(4 / 6, 0.0001));
      expect(summary.month.taken, 4);
      expect(summary.month.skipped, 1);
      expect(summary.month.missed, 1);
      expect(summary.month.rate, closeTo(4 / 6, 0.0001));
    });

    test('returns null without recorded days and null rate without due', () {
      final now = DateTime(2026, 6, 10);
      expect(
        summarizeDoseAdherence(currentMonthDays: const [], now: now),
        isNull,
      );

      final plannedOnly = summarizeDoseAdherence(
        currentMonthDays: [_day('2026-06-10')],
        now: now,
      );
      expect(plannedOnly, isNotNull);
      expect(plannedOnly!.week.rate, isNull);
      expect(plannedOnly.month.rate, isNull);
    });
  });

  group('luminous.adherence gate', () {
    test('registers dose.adherence only when plugin gate is on', () {
      expect(
        buildComponentRegistry(registerAdherence: true).find(reviewAdherenceId),
        isNotNull,
      );
      expect(
        buildComponentRegistry(
          registerAdherence: false,
        ).find(reviewAdherenceId),
        isNull,
      );
      final review = buildSurfaceCatalog().definitionOf(SurfaceId.review)!;
      expect(review.owned, contains(reviewAdherenceId));
      expect(
        review.defaultLayout.placements.map((placement) => placement.id),
        isNot(contains(reviewAdherenceId)),
      );
    });
  });

  testWidgets('DoseAdherenceSection renders rates and counts at large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    const summary = DoseAdherenceSummary(
      week: DoseAdherenceWindow(taken: 3, skipped: 1, missed: 0),
      month: DoseAdherenceWindow(taken: 10, skipped: 2, missed: 1),
    );

    await tester.pumpWidget(
      const TestForuiApp(
        textScale: 1.3,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: DoseAdherenceSection(summary: summary),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('review-dose-adherence-card')), findsOneWidget);
    expect(find.text('用药依从'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('77%'), findsOneWidget);
    expect(find.text('已服 3 · 跳过 1 · 漏服 0'), findsOneWidget);
    expect(find.text('已服 10 · 跳过 2 · 漏服 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
