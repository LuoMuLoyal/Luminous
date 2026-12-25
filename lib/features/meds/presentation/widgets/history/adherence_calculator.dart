// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Sources: lib/domain/usecases/dose_schedule_builder.dart,
//          lib/domain/usecases/adherence_calculator.dart (logic)
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: pure domain logic kept verbatim (combined the small
// dose schedule builder with the adherence calculator so the calendar can be
// fed from host medications + logs). No behavioural changes.
import '../taper/medication.dart';
import '../taper/taper_phase_resolver.dart';
import 'history_models.dart';

/// Builds exact dose occurrences from all three schedule types.
abstract final class DoseScheduleBuilder {
  /// Doses for [date] after applying the medication's current active phase.
  static List<DoseSlot> slotsForDate(Medication medication, DateTime date) {
    final DateTime day = LocalDate.dayOnlyLocal(date);
    final DatedPhase? active = TaperPhaseResolver.phaseAt(medication, day);
    if (active == null) return const <DoseSlot>[];

    final List<DateTime> occurrences = List<DateTime>.of(
      switch (medication.scheduleType) {
        MedicationScheduleType.fixed => _fixedTimes(medication, day),
        MedicationScheduleType.weekly => _weeklyTimes(medication, day),
        MedicationScheduleType.interval => _intervalTimes(medication, day),
      },
    );
    occurrences.sort();
    return occurrences
        .map(
          (DateTime time) => DoseSlot(
            medication: medication,
            scheduledAt: time,
            dose: active.phase.dose,
            unit: active.phase.unit,
            phaseIndex: active.index,
          ),
        )
        .toList(growable: false);
  }

  /// All doses in an inclusive date range.
  static List<DoseSlot> slotsBetween(
    Iterable<Medication> medications,
    DateTime start,
    DateTime end,
  ) {
    final DateTime first = LocalDate.dayOnlyLocal(start);
    final DateTime last = LocalDate.dayOnlyLocal(end);
    final List<DoseSlot> result = <DoseSlot>[];
    for (final Medication medication in medications) {
      for (
        DateTime day = first;
        !day.isAfter(last);
        day = day.add(const Duration(days: 1))
      ) {
        result.addAll(slotsForDate(medication, day));
      }
    }
    result.sort(
      (DoseSlot a, DoseSlot b) => a.scheduledAt.compareTo(b.scheduledAt),
    );
    return result;
  }

  static List<DateTime> _fixedTimes(Medication medication, DateTime day) {
    return medication.times
        .map((int minutes) => LocalDate.atMinutes(day, minutes))
        .toList();
  }

  static List<DateTime> _weeklyTimes(Medication medication, DateTime day) {
    if (!medication.weekdays.contains(day.weekday)) {
      return const <DateTime>[];
    }
    return _fixedTimes(medication, day);
  }

  static List<DateTime> _intervalTimes(Medication medication, DateTime day) {
    if (medication.times.isEmpty || medication.intervalHours <= 0) {
      return const <DateTime>[];
    }
    final DateTime startDay = LocalDate.dayOnlyLocal(medication.startDate);
    final anchor = LocalDate.atMinutes(startDay, medication.times.first);
    final DateTime dayStart = day;
    final DateTime dayEnd = LocalDate.endOfDayLocal(day);
    final int step = medication.intervalHours * Duration.minutesPerHour;
    if (step <= 0) return const <DateTime>[];

    int index = 0;
    if (dayStart.isAfter(anchor)) {
      final int minutes = dayStart.difference(anchor).inMinutes;
      index = (minutes / step).ceil();
    }
    DateTime cursor = anchor.add(Duration(minutes: step * index));
    final List<DateTime> result = <DateTime>[];
    while (!cursor.isAfter(dayEnd)) {
      if (!cursor.isBefore(dayStart)) result.add(cursor);
      cursor = cursor.add(Duration(minutes: step));
    }
    return result;
  }
}

/// Joins generated schedules with logs and computes adherence.
abstract final class AdherenceCalculator {
  static MonthHistory month({
    required List<Medication> medications,
    required List<DoseLog> logs,
    required DateTime month,
    required DateTime now,
  }) {
    final DateTime first = DateTime(month.year, month.month);
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    final Map<String, DoseLog> logsByDose = _indexLogs(logs);
    final List<DayHistory> days = <DayHistory>[];
    int taken = 0;
    int skipped = 0;
    int missed = 0;

    for (
      DateTime day = first;
      !day.isAfter(last);
      day = day.add(const Duration(days: 1))
    ) {
      final List<DoseSlot> slots = DoseScheduleBuilder.slotsBetween(
        medications,
        day,
        day,
      );
      final List<DoseEntry> entries = _entries(slots, logsByDose, now);
      final _Counts counts = _counts(entries, day, now);
      taken += counts.taken;
      skipped += counts.skipped;
      missed += counts.missed;
      if (entries.isNotEmpty) {
        days.add(
          DayHistory(
            date: day,
            entries: entries,
            status: _status(counts, entries, now, day),
            takenCount: counts.taken,
            skippedCount: counts.skipped,
            missedCount: counts.missed,
          ),
        );
      }
    }

    final int due = taken + skipped + missed;
    return MonthHistory(
      month: first,
      days: days,
      takenCount: taken,
      skippedCount: skipped,
      missedCount: missed,
      adherence: due == 0 ? null : taken / due,
    );
  }

  static DayHistory day({
    required List<Medication> medications,
    required List<DoseLog> logs,
    required DateTime date,
    required DateTime now,
  }) {
    final List<DoseSlot> slots = DoseScheduleBuilder.slotsBetween(
      medications,
      date,
      date,
    );
    final List<DoseEntry> entries = _entries(slots, _indexLogs(logs), now);
    final _Counts counts = _counts(entries, LocalDate.dayOnlyLocal(date), now);
    return DayHistory(
      date: LocalDate.dayOnlyLocal(date),
      entries: entries,
      status: _status(counts, entries, now, LocalDate.dayOnlyLocal(date)),
      takenCount: counts.taken,
      skippedCount: counts.skipped,
      missedCount: counts.missed,
    );
  }

  static Map<String, DoseLog> _indexLogs(List<DoseLog> logs) {
    return <String, DoseLog>{
      for (final DoseLog log in logs)
        '${log.medicationId}:${log.scheduledAt.millisecondsSinceEpoch}': log,
    };
  }

  static List<DoseEntry> _entries(
    List<DoseSlot> slots,
    Map<String, DoseLog> logs,
    DateTime now,
  ) {
    return slots
        .map(
          (DoseSlot slot) => DoseEntry(
            slot: slot,
            log:
                logs['${slot.medication.id}:${slot.scheduledAt.millisecondsSinceEpoch}'],
            now: now,
          ),
        )
        .toList();
  }

  static _Counts _counts(List<DoseEntry> entries, DateTime day, DateTime now) {
    int taken = 0;
    int skipped = 0;
    int missed = 0;
    for (final DoseEntry entry in entries) {
      final log = entry.log;
      if (log != null) {
        if (log.isTaken) {
          taken++;
        } else {
          skipped++;
        }
      } else if (!entry.slot.scheduledAt.isAfter(now)) {
        missed++;
      }
    }
    return _Counts(taken: taken, skipped: skipped, missed: missed);
  }

  static DayHistoryStatus _status(
    _Counts counts,
    List<DoseEntry> entries,
    DateTime now,
    DateTime day,
  ) {
    if (entries.isEmpty) return DayHistoryStatus.none;
    if (counts.missed > 0) return DayHistoryStatus.missed;
    if (counts.skipped > 0) return DayHistoryStatus.skipped;
    if (counts.taken > 0 && counts.taken == counts.taken + counts.skipped) {
      final bool anyFuture = entries.any(
        (DoseEntry entry) => entry.slot.scheduledAt.isAfter(now),
      );
      if (anyFuture && LocalDate.isSameDay(day, now)) {
        return DayHistoryStatus.upcoming;
      }
      return DayHistoryStatus.taken;
    }
    if (entries.any((DoseEntry e) => e.slot.scheduledAt.isAfter(now))) {
      return DayHistoryStatus.upcoming;
    }
    return DayHistoryStatus.none;
  }
}

class _Counts {
  const _Counts({
    required this.taken,
    required this.skipped,
    required this.missed,
  });

  final int taken;
  final int skipped;
  final int missed;
}
