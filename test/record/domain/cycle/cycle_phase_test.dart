import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/cycle/cycle_phase.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';

final _createdAt = DateTime(2026, 1, 1);

CycleEntry _period(
  DateTime date, {
  bool predicted = false,
  bool uncertain = false,
}) {
  return CycleEntry(
    id: 'period-${date.toIso8601String()}',
    date: date,
    type: CycleEntryType.period,
    flow: CycleFlow.medium,
    symptoms: const [],
    predicted: predicted,
    uncertain: uncertain,
    createdAt: _createdAt,
    updatedAt: _createdAt,
  );
}

CycleEntry _fertile(DateTime date) {
  return CycleEntry(
    id: 'fertile-${date.toIso8601String()}',
    date: date,
    type: CycleEntryType.fertile,
    symptoms: const [],
    predicted: false,
    uncertain: false,
    createdAt: _createdAt,
    updatedAt: _createdAt,
  );
}

List<CycleEntry> _periodDays(DateTime start, int days) => [
  for (var i = 0; i < days; i++) _period(start.add(Duration(days: i))),
];

void main() {
  group('cycleForecastForDate', () {
    test('returns null without actual period data', () {
      expect(
        cycleForecastForDate(date: DateTime(2026, 6, 10), entries: const []),
        isNull,
      );
      final predictedOnly = [
        _period(DateTime(2026, 6, 2), predicted: true),
        _period(DateTime(2026, 6, 3), uncertain: true),
      ];
      expect(
        cycleForecastForDate(
          date: DateTime(2026, 6, 10),
          entries: predictedOnly,
        ),
        isNull,
      );
      expect(
        cycleForecastForDate(
          date: DateTime(2026, 6, 1),
          entries: _periodDays(DateTime(2026, 6, 2), 5),
        ),
        isNull,
      );
    });

    test('period day is menstruation with day of cycle and zero countdown', () {
      final entries = _periodDays(DateTime(2026, 6, 2), 5);
      final forecast = cycleForecastForDate(
        date: DateTime(2026, 6, 4),
        entries: entries,
      )!;
      expect(forecast.dayOfCycle, 3);
      expect(forecast.daysUntilNextPeriod, 0);
      expect(forecast.phase, CyclePhase.menstruation);
      expect(forecast.averageCycleLength, 28);
      expect(forecast.averagePeriodLength, 5);
      expect(forecast.nextPeriodStart, DateTime(2026, 6, 30));
    });

    test('follicular day reports fertile window countdown', () {
      final entries = _periodDays(DateTime(2026, 6, 2), 5);
      final forecast = cycleForecastForDate(
        date: DateTime(2026, 6, 9),
        entries: entries,
      )!;
      expect(forecast.dayOfCycle, 8);
      expect(forecast.daysUntilNextPeriod, 21);
      expect(forecast.phase, CyclePhase.follicular);
      expect(forecast.fertileWindowStart, DateTime(2026, 6, 11));
      expect(forecast.fertileWindowEnd, DateTime(2026, 6, 16));
      expect(forecast.daysUntilNextFertileWindow, 2);
      expect(forecast.isFertile, isFalse);
    });

    test('fertile window and actual fertile event map to ovulation', () {
      final entries = _periodDays(DateTime(2026, 6, 2), 5);
      final inWindow = cycleForecastForDate(
        date: DateTime(2026, 6, 13),
        entries: entries,
      )!;
      expect(inWindow.phase, CyclePhase.ovulation);
      expect(inWindow.isFertile, isTrue);
      expect(inWindow.daysUntilNextFertileWindow, 0);

      final actualEvent = cycleForecastForDate(
        date: DateTime(2026, 6, 9),
        entries: [...entries, _fertile(DateTime(2026, 6, 9))],
      )!;
      expect(actualEvent.isFertile, isTrue);
      expect(actualEvent.phase, CyclePhase.ovulation);
    });

    test('luteal days near next period and next-cycle fertile window', () {
      final entries = _periodDays(DateTime(2026, 6, 2), 5);
      final nearPeriod = cycleForecastForDate(
        date: DateTime(2026, 6, 29),
        entries: entries,
      )!;
      expect(nearPeriod.daysUntilNextPeriod, 1);
      expect(nearPeriod.phase, CyclePhase.luteal);

      final predictedStartDay = cycleForecastForDate(
        date: DateTime(2026, 6, 30),
        entries: entries,
      )!;
      expect(predictedStartDay.daysUntilNextPeriod, 0);
      expect(predictedStartDay.phase, CyclePhase.luteal);
      expect(predictedStartDay.fertileWindowStart, DateTime(2026, 7, 9));
      expect(predictedStartDay.fertileWindowEnd, DateTime(2026, 7, 14));
      expect(predictedStartDay.daysUntilNextFertileWindow, 9);
    });

    test('derives average cycle length from multiple actual period starts', () {
      final entries = [
        ..._periodDays(DateTime(2026, 5, 1), 5),
        ..._periodDays(DateTime(2026, 5, 31), 4),
      ];
      final forecast = cycleForecastForDate(
        date: DateTime(2026, 6, 10),
        entries: entries,
      )!;
      expect(forecast.averageCycleLength, 30);
      expect(forecast.averagePeriodLength, 5);
      expect(forecast.dayOfCycle, 11);
      expect(forecast.nextPeriodStart, DateTime(2026, 6, 30));
      expect(forecast.daysUntilNextPeriod, 20);
      expect(forecast.phase, CyclePhase.follicular);
      expect(forecast.fertileWindowStart, DateTime(2026, 6, 11));
      expect(forecast.daysUntilNextFertileWindow, 1);
    });

    test('ignores predicted and uncertain entries when counting averages', () {
      final entries = [
        ..._periodDays(DateTime(2026, 5, 1), 5),
        ..._periodDays(DateTime(2026, 5, 31), 4),
        _period(DateTime(2026, 6, 2), predicted: true),
        _period(DateTime(2026, 6, 3), uncertain: true),
      ];
      final forecast = cycleForecastForDate(
        date: DateTime(2026, 6, 10),
        entries: entries,
      )!;
      expect(forecast.averageCycleLength, 30);
      expect(forecast.nextPeriodStart, DateTime(2026, 6, 30));
    });
  });
}
