// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.

import 'dose_record.dart';
import 'dose_scheduler.dart';
import 'scheduled_medication.dart';

/// Aggregate adherence over a window: how many doses were scheduled (and
/// already due) versus taken/skipped.
final class AdherenceStats {
  const AdherenceStats({
    required this.scheduled,
    required this.taken,
    required this.skipped,
  });

  static const AdherenceStats empty = AdherenceStats(
    scheduled: 0,
    taken: 0,
    skipped: 0,
  );

  final int scheduled;
  final int taken;
  final int skipped;

  int get missed => scheduled - taken - skipped;

  /// taken ÷ scheduled, or null when nothing was scheduled.
  double? get rate => scheduled == 0 ? null : taken / scheduled;
}

/// Adherence for a single calendar day.
final class DayAdherence {
  const DayAdherence({
    required this.day,
    required this.scheduled,
    required this.taken,
  });

  final DateTime day;
  final int scheduled;
  final int taken;

  double? get rate => scheduled == 0 ? null : taken / scheduled;

  bool get isPerfect => scheduled > 0 && taken == scheduled;
}

/// Pure-Dart adherence math over scheduled medications and dose records.
///
/// Only doses that are already due (`time <= now`) count as "scheduled", so a
/// dose later today never lowers today's adherence in advance. Wellness
/// estimates only; not medical advice.
final class AdherenceCalculator {
  const AdherenceCalculator({this.scheduler = const DoseScheduler()});

  final DoseScheduler scheduler;

  /// Adherence over the last [days] calendar days, ending at [now]
  /// (inclusive of today so far). Non-positive [days] yields
  /// [AdherenceStats.empty].
  AdherenceStats period({
    required List<ScheduledMedication> medications,
    required List<DoseRecord> records,
    required DateTime now,
    required int days,
  }) {
    if (days <= 0) return AdherenceStats.empty;

    var scheduled = 0;
    var taken = 0;
    var skipped = 0;
    for (final day in daily(
      medications: medications,
      records: records,
      now: now,
      days: days,
    )) {
      scheduled += day.scheduled;
      taken += day.taken;
    }
    final outcomes = _outcomesByKey(records);
    for (final dose in _dueDoses(medications, now, days)) {
      if (outcomes[dose] == DoseOutcome.skipped) skipped++;
    }
    return AdherenceStats(scheduled: scheduled, taken: taken, skipped: skipped);
  }

  /// One entry per day for the last [days] days, oldest first. The last entry
  /// is today, counting only doses due so far. Non-positive [days] yields an
  /// empty list.
  List<DayAdherence> daily({
    required List<ScheduledMedication> medications,
    required List<DoseRecord> records,
    required DateTime now,
    required int days,
  }) {
    if (days <= 0) return const [];

    final outcomes = _outcomesByKey(records);
    final today = DateTime(now.year, now.month, now.day);
    final result = <DayAdherence>[];
    for (var i = days - 1; i >= 0; i--) {
      // Calendar-field construction steps days safely across DST.
      final day = DateTime(today.year, today.month, today.day - i);
      final doses = scheduler
          .forDay(medications: medications, day: day)
          .where((dose) => !dose.time.isAfter(now))
          .toList();
      final taken = doses
          .where((dose) => outcomes[dose.key] == DoseOutcome.taken)
          .length;
      result.add(DayAdherence(day: day, scheduled: doses.length, taken: taken));
    }
    return result;
  }

  /// One [DayAdherence] per calendar day of the month containing [month], in
  /// day order. Days after [now] have nothing due yet, so they come back with
  /// `scheduled == 0` (rendered as "no data" in the heatmap).
  List<DayAdherence> forMonth({
    required List<ScheduledMedication> medications,
    required List<DoseRecord> records,
    required DateTime month,
    required DateTime now,
  }) {
    final outcomes = _outcomesByKey(records);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final result = <DayAdherence>[];
    for (var dayOfMonth = 1; dayOfMonth <= daysInMonth; dayOfMonth++) {
      final day = DateTime(month.year, month.month, dayOfMonth);
      final doses = scheduler
          .forDay(medications: medications, day: day)
          .where((dose) => !dose.time.isAfter(now))
          .toList();
      final taken = doses
          .where((dose) => outcomes[dose.key] == DoseOutcome.taken)
          .length;
      result.add(DayAdherence(day: day, scheduled: doses.length, taken: taken));
    }
    return result;
  }

  /// Adherence per medication id over the last [days] days. Non-positive
  /// [days] yields zero counts for every medication.
  Map<String, AdherenceStats> perMedication({
    required List<ScheduledMedication> medications,
    required List<DoseRecord> records,
    required DateTime now,
    required int days,
  }) {
    final outcomes = _outcomesByKey(records);
    final counters = <String, List<int>>{
      for (final medication in medications) medication.id: [0, 0, 0],
    };
    if (days > 0) {
      for (final medication in medications) {
        for (final outcome in _dueDoses(
          [medication],
          now,
          days,
        ).map((key) => outcomes[key])) {
          final counter = counters[medication.id]!;
          counter[0]++;
          if (outcome == DoseOutcome.taken) counter[1]++;
          if (outcome == DoseOutcome.skipped) counter[2]++;
        }
      }
    }
    return counters.map(
      (id, counter) => MapEntry(
        id,
        AdherenceStats(
          scheduled: counter[0],
          taken: counter[1],
          skipped: counter[2],
        ),
      ),
    );
  }

  /// Number of consecutive "perfect" days (every due dose taken) ending today
  /// or yesterday.
  ///
  /// - Days with nothing scheduled neither extend nor break the streak.
  /// - Today extends the streak when every dose due so far is taken; an
  ///   incomplete today does not break it (the user can still catch up).
  int perfectDayStreak({
    required List<ScheduledMedication> medications,
    required List<DoseRecord> records,
    required DateTime now,
    int maxLookbackDays = 365,
  }) {
    if (maxLookbackDays <= 0) return 0;

    final outcomes = _outcomesByKey(records);
    var streak = 0;
    for (var i = 0; i < maxLookbackDays; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      final doses = scheduler
          .forDay(medications: medications, day: day)
          .where((dose) => !dose.time.isAfter(now))
          .toList();
      if (doses.isEmpty) continue;
      final allTaken = doses.every(
        (dose) => outcomes[dose.key] == DoseOutcome.taken,
      );
      if (allTaken) {
        streak++;
      } else if (i == 0) {
        continue; // Today is still in progress — neutral, keep looking back.
      } else {
        break;
      }
    }
    return streak;
  }

  /// Dose keys due within the last [days] days ending at [now].
  Iterable<String> _dueDoses(
    List<ScheduledMedication> medications,
    DateTime now,
    int days,
  ) {
    final start = DateTime(now.year, now.month, now.day - (days - 1));
    return scheduler
        .generate(medications: medications, rangeStart: start, rangeEnd: now)
        .map((dose) => dose.key);
  }

  static Map<String, DoseOutcome> _outcomesByKey(List<DoseRecord> records) => {
    for (final record in records) record.doseKey: record.outcome,
  };
}
