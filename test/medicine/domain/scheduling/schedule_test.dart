import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/medicine/domain/scheduling/schedule.dart';
import 'package:luminous/features/medicine/domain/scheduling/scheduled_medication.dart';

void main() {
  group('DoseTime', () {
    test('formats, parses minutes of day, and orders chronologically', () {
      const early = DoseTime(hour: 8, minute: 5);
      const late = DoseTime(hour: 20, minute: 0);

      expect(early.minutesOfDay, 485);
      expect(early.toJson(), '08:05');
      expect(early.compareTo(late), lessThan(0));
      expect(late.compareTo(early), greaterThan(0));
      expect(
        early.onDay(DateTime(2026, 6, 1, 23, 30)),
        DateTime(2026, 6, 1, 8, 5),
      );
      expect(early, const DoseTime(hour: 8, minute: 5));
      expect(early.hashCode, const DoseTime(hour: 8, minute: 5).hashCode);
    });

    test('builds wall-clock time on DST transition dates', () {
      const dose = DoseTime(hour: 8, minute: 0);
      // 2026-03-08 is the US spring-forward date; 2026-11-01 is fall-back.
      expect(dose.onDay(DateTime(2026, 3, 8)), DateTime(2026, 3, 8, 8));
      expect(dose.onDay(DateTime(2026, 11, 1)), DateTime(2026, 11, 1, 8));
    });
  });

  group('LuminousWeekday', () {
    test('maps Dart weekday to 0=Sun..6=Sat', () {
      expect(LuminousWeekday.of(DateTime(2026, 6, 7)), LuminousWeekday.sunday);
      expect(LuminousWeekday.of(DateTime(2026, 6, 1)), LuminousWeekday.monday);
      expect(
        LuminousWeekday.of(DateTime(2026, 6, 6)),
        LuminousWeekday.saturday,
      );
      expect(LuminousWeekday.all, {0, 1, 2, 3, 4, 5, 6});
    });
  });

  group('Schedule.weekly', () {
    test('uses Luminous 0=Sun..6=Sat numbering', () {
      const schedule = Schedule.weekly(
        times: [DoseTime(hour: 8, minute: 0)],
        weekdays: {LuminousWeekday.sunday, LuminousWeekday.saturday},
      );
      final anchor = DateTime(2026, 1, 1);

      expect(schedule.occursOn(DateTime(2026, 6, 7), anchor), isTrue); // Sun
      expect(schedule.occursOn(DateTime(2026, 6, 6), anchor), isTrue); // Sat
      expect(schedule.occursOn(DateTime(2026, 6, 5), anchor), isFalse); // Fri
    });

    test('no selected weekdays never occurs', () {
      const schedule = Schedule.weekly(times: [], weekdays: {});
      expect(
        schedule.occursOn(DateTime(2026, 6, 1), DateTime(2026, 1, 1)),
        isFalse,
      );
    });

    test('sortedTimes orders unsorted times without mutating input', () {
      final times = [
        const DoseTime(hour: 20, minute: 0),
        const DoseTime(hour: 8, minute: 0),
        const DoseTime(hour: 12, minute: 15),
      ];
      final schedule = Schedule.weekly(
        times: times,
        weekdays: {LuminousWeekday.monday},
      );
      expect(schedule.sortedTimes.map((t) => t.hour), [8, 12, 20]);
      expect(times.first.hour, 20);
    });
  });

  group('Schedule.interval', () {
    test('anchors every-N-days to the start date and rejects earlier days', () {
      const schedule = Schedule.interval(
        times: [DoseTime(hour: 9, minute: 0)],
        everyDays: 5,
      );
      final anchor = DateTime(2026, 5, 30);

      expect(schedule.occursOn(DateTime(2026, 5, 29), anchor), isFalse);
      expect(schedule.occursOn(DateTime(2026, 5, 30), anchor), isTrue);
      expect(schedule.occursOn(DateTime(2026, 6, 3), anchor), isFalse);
      expect(schedule.occursOn(DateTime(2026, 6, 4), anchor), isTrue);
      expect(schedule.occursOn(DateTime(2026, 6, 9), anchor), isTrue);
    });

    test('counts calendar days across month/year and DST boundaries', () {
      const schedule = Schedule.interval(
        times: [DoseTime(hour: 8, minute: 0)],
        everyDays: 2,
      );
      // US DST spring-forward falls on 2026-03-08.
      final anchor = DateTime(2026, 3, 7, 23, 30);
      expect(schedule.occursOn(DateTime(2026, 3, 8), anchor), isFalse);
      expect(schedule.occursOn(DateTime(2026, 3, 9), anchor), isTrue);
      expect(schedule.occursOn(DateTime(2026, 3, 11), anchor), isTrue);

      // Year boundary: Dec 31 -> Jan 2 is two calendar days.
      final yearAnchor = DateTime(2025, 12, 31);
      expect(schedule.occursOn(DateTime(2026, 1, 1), yearAnchor), isFalse);
      expect(schedule.occursOn(DateTime(2026, 1, 2), yearAnchor), isTrue);
    });

    test('every day behaves like daily', () {
      const schedule = Schedule.interval(
        times: [DoseTime(hour: 9, minute: 0)],
        everyDays: 1,
      );
      final anchor = DateTime(2026, 6, 1);
      for (var day = 1; day <= 7; day++) {
        expect(schedule.occursOn(DateTime(2026, 6, day), anchor), isTrue);
      }
    });
  });

  group('Schedule.asNeeded', () {
    test('never occurs on scheduled days and has no times', () {
      const schedule = Schedule.asNeeded();
      expect(schedule.type, ScheduleType.asNeeded);
      expect(schedule.times, isEmpty);
      expect(
        schedule.occursOn(DateTime(2026, 6, 1), DateTime(2026, 1, 1)),
        isFalse,
      );
    });
  });

  group('ScheduledMedication', () {
    test('active range is date-granular and inclusive', () {
      final medication = ScheduledMedication(
        id: 'm1',
        schedule: const Schedule.asNeeded(),
        startDate: DateTime(2026, 6, 2, 22),
        endDate: DateTime(2026, 6, 4, 1),
      );
      expect(medication.isActiveOn(DateTime(2026, 6, 1, 23, 59)), isFalse);
      expect(medication.isActiveOn(DateTime(2026, 6, 2)), isTrue);
      expect(medication.isActiveOn(DateTime(2026, 6, 4, 23, 59)), isTrue);
      expect(medication.isActiveOn(DateTime(2026, 6, 5)), isFalse);
    });

    test('open-ended range has no end bound', () {
      final medication = ScheduledMedication(
        id: 'm1',
        schedule: const Schedule.asNeeded(),
        startDate: DateTime(2026, 6, 1),
      );
      expect(medication.isActiveOn(DateTime(2030, 1, 1)), isTrue);
    });
  });
}
