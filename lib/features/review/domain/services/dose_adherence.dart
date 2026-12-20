/// One day of due dose outcomes (taken / skipped / missed).
class DoseAdherenceDay {
  const DoseAdherenceDay({
    required this.date,
    required this.taken,
    required this.skipped,
    required this.missed,
  });

  final DateTime date;
  final int taken;
  final int skipped;
  final int missed;
}

/// Taken / skipped / missed counts for one adherence window.
class DoseAdherenceWindow {
  const DoseAdherenceWindow({
    required this.taken,
    required this.skipped,
    required this.missed,
  });

  final int taken;
  final int skipped;
  final int missed;

  int get due => taken + skipped + missed;

  double? get rate => due == 0 ? null : taken / due;
}

/// Rolling 7-day and current-month adherence derived from monthly dose history.
class DoseAdherenceSummary {
  const DoseAdherenceSummary({required this.week, required this.month});

  final DoseAdherenceWindow week;
  final DoseAdherenceWindow month;
}

/// Summarizes recorded dose outcomes for the last 7 days and the current month.
///
/// Only due outcomes (taken / skipped / missed) enter the denominator; planned
/// doses are ignored. Returns `null` when the current month has no recorded
/// dose days at all.
DoseAdherenceSummary? summarizeDoseAdherence({
  required List<DoseAdherenceDay> currentMonthDays,
  List<DoseAdherenceDay> previousMonthDays = const [],
  required DateTime now,
}) {
  if (currentMonthDays.isEmpty) return null;

  final today = DateTime(now.year, now.month, now.day);
  final weekStart = DateTime(today.year, today.month, today.day - 6);
  final weekDays = <DoseAdherenceDay>[...previousMonthDays, ...currentMonthDays]
      .where((day) {
        final date = DateTime(day.date.year, day.date.month, day.date.day);
        return !date.isBefore(weekStart) && !date.isAfter(today);
      });

  return DoseAdherenceSummary(
    week: _sum(weekDays),
    month: _sum(currentMonthDays),
  );
}

DoseAdherenceWindow _sum(Iterable<DoseAdherenceDay> days) {
  var taken = 0;
  var skipped = 0;
  var missed = 0;
  for (final day in days) {
    taken += day.taken;
    skipped += day.skipped;
    missed += day.missed;
  }
  return DoseAdherenceWindow(taken: taken, skipped: skipped, missed: missed);
}
