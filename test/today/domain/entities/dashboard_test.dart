import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/today/domain/entities/dashboard.dart';

void main() {
  group('todayDayMomentFromHour', () {
    test('returns morning for hour 0', () {
      expect(todayDayMomentFromHour(0), TodayDayMoment.morning);
    });

    test('returns morning for hour 6', () {
      expect(todayDayMomentFromHour(6), TodayDayMoment.morning);
    });

    test('returns morning for hour 11', () {
      expect(todayDayMomentFromHour(11), TodayDayMoment.morning);
    });

    test('returns afternoon for hour 12', () {
      expect(todayDayMomentFromHour(12), TodayDayMoment.afternoon);
    });

    test('returns afternoon for hour 15', () {
      expect(todayDayMomentFromHour(15), TodayDayMoment.afternoon);
    });

    test('returns afternoon for hour 17', () {
      expect(todayDayMomentFromHour(17), TodayDayMoment.afternoon);
    });

    test('returns evening for hour 18', () {
      expect(todayDayMomentFromHour(18), TodayDayMoment.evening);
    });

    test('returns evening for hour 23', () {
      expect(todayDayMomentFromHour(23), TodayDayMoment.evening);
    });
  });

  group('TodayWaterSummary.progress', () {
    TodayObservedMetric observed(double value) => TodayObservedMetric(
      value: value,
      state: TodayObservedMetricState.observed,
      coverage: TodayObservedMetricCoverage.sufficient,
      sources: const [TodayObservedMetricSource.manual],
      observedCount: 1,
      expectedCount: null,
      windowStart: '2026-08-11',
      windowEnd: '2026-08-11',
    );

    test('returns 0.0 when no observed metric exists', () {
      const summary = TodayWaterSummary(targetCount: 8);
      expect(summary.progress, 0.0);
    });

    test('returns 0.0 when target is 0', () {
      expect(
        TodayWaterSummary(
          targetCount: 0,
          observedMetric: observed(1000),
        ).progress,
        0.0,
      );
    });

    test('does not infer progress from counts when metric is unknown', () {
      const summary = TodayWaterSummary(
        targetCount: 8,
        observedMetric: TodayObservedMetric(
          value: null,
          state: TodayObservedMetricState.unknown,
          coverage: TodayObservedMetricCoverage.none,
          sources: [TodayObservedMetricSource.manual],
          observedCount: 0,
          expectedCount: null,
          windowStart: '2026-08-11',
          windowEnd: '2026-08-11',
        ),
      );

      expect(summary.progress, 0.0);
    });

    test('returns 0.0 when target is negative', () {
      expect(
        TodayWaterSummary(
          targetCount: -1,
          observedMetric: observed(1000),
        ).progress,
        0.0,
      );
    });

    test('returns ratio from observed ml', () {
      expect(
        TodayWaterSummary(
          targetCount: 8,
          observedMetric: observed(1000),
        ).progress,
        0.5,
      );
    });

    test('returns 1.0 when observed ml equals target', () {
      expect(
        TodayWaterSummary(
          targetCount: 8,
          observedMetric: observed(2000),
        ).progress,
        1.0,
      );
    });

    test('clamps to 1.0 when observed ml exceeds target', () {
      expect(
        TodayWaterSummary(
          targetCount: 8,
          observedMetric: observed(2500),
        ).progress,
        1.0,
      );
    });
  });

  group('TodayDashboard.signedOut', () {
    test('derives moment from current hour', () {
      final expected = todayDayMomentFromHour(DateTime.now().hour);
      expect(TodayDashboard.signedOut().user.moment, expected);
    });

    test('has no fake target and no observed water metric', () {
      final dashboard = TodayDashboard.signedOut();
      expect(dashboard.water.observedMl, isNull);
      expect(dashboard.water.targetCount, 0);
      expect(dashboard.water.progress, 0.0);
    });

    test('has zero medication', () {
      final dashboard = TodayDashboard.signedOut();
      expect(dashboard.medication.medicineCount, 0);
      expect(dashboard.medication.pendingCount, 0);
    });

    test('has empty vitals list', () {
      expect(TodayDashboard.signedOut().vitals, isEmpty);
    });

    test('has empty environment signals', () {
      expect(TodayDashboard.signedOut().environment.signals, isEmpty);
    });
  });

  test('TodayObservedMetric preserves sparse observation semantics', () {
    const metric = TodayObservedMetric(
      value: null,
      state: TodayObservedMetricState.unknown,
      coverage: TodayObservedMetricCoverage.none,
      sources: [TodayObservedMetricSource.manual],
      observedCount: 0,
      expectedCount: null,
      windowStart: '2026-08-11',
      windowEnd: '2026-08-11',
    );

    expect(metric.value, isNull);
    expect(metric.state, TodayObservedMetricState.unknown);
    expect(metric.coverage, TodayObservedMetricCoverage.none);
    expect(metric.sources, [TodayObservedMetricSource.manual]);
    expect(metric.observedCount, 0);
    expect(metric.expectedCount, isNull);
  });
}
