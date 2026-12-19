// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.

import 'scheduled_dose.dart';
import 'scheduled_medication.dart';

/// Pure-Dart schedule engine. Expands schedules into the concrete
/// [ScheduledDose] occurrences that fall inside a time range.
///
/// Rules:
/// - A dose is included when `rangeStart <= dose.time <= rangeEnd`.
/// - A medication only produces doses on days inside its active range
///   (`startDate`..`endDate`, both inclusive, date granularity).
/// - Interval schedules are anchored to the medication start date: doses fall
///   on start date, start date + N days, start date + 2N days, ...
/// - As-needed schedules never produce scheduled doses.
/// - Archived medications never produce scheduled doses.
final class DoseScheduler {
  const DoseScheduler();

  /// All doses for [medications] within `[rangeStart, rangeEnd]` (inclusive),
  /// sorted by time, then medication id.
  List<ScheduledDose> generate({
    required List<ScheduledMedication> medications,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (rangeEnd.isBefore(rangeStart)) return const [];

    final doses = <ScheduledDose>[];
    final firstDay = _dateOnly(rangeStart);
    final lastDay = _dateOnly(rangeEnd);

    for (final medication in medications) {
      if (medication.archived) continue;
      var day = firstDay;
      while (!day.isAfter(lastDay)) {
        if (medication.isActiveOn(day) &&
            medication.schedule.occursOn(day, medication.startDate)) {
          for (final time in medication.schedule.sortedTimes) {
            final doseTime = time.onDay(day);
            if (!doseTime.isBefore(rangeStart) && !doseTime.isAfter(rangeEnd)) {
              doses.add(
                ScheduledDose(medicationId: medication.id, time: doseTime),
              );
            }
          }
        }
        // Construct the next calendar day explicitly; adding a Duration to a
        // local DateTime drifts across DST transitions.
        day = DateTime(day.year, day.month, day.day + 1);
      }
    }

    doses.sort();
    return doses;
  }

  /// All doses scheduled on the calendar day containing [day].
  ///
  /// Uses the calendar day's wall-clock bounds (not `start + 24h`) so DST
  /// transition days still cover exactly that calendar day.
  List<ScheduledDose> forDay({
    required List<ScheduledMedication> medications,
    required DateTime day,
  }) {
    final start = _dateOnly(day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    return generate(medications: medications, rangeStart: start, rangeEnd: end);
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
