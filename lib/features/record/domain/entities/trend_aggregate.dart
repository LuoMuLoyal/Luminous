import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:meta/meta.dart';

/// Window length of the inline record trend card.
enum RecordTrendPeriod {
  week(7),
  month(30);

  const RecordTrendPeriod(this.days);

  final int days;
}

/// One day in a [RecordTrendAggregate] window.
///
/// A recorded day may still have no numeric [value] (for example a water
/// record logged in cups rather than millilitres): coverage counts it, while
/// the chart and average only use days with a comparable value. Unrecorded
/// days are gaps, never zero.
@immutable
final class RecordDailyPoint {
  const RecordDailyPoint({
    required this.date,
    required this.recorded,
    this.value,
  });

  final DateTime date;
  final bool recorded;
  final double? value;
}

/// Aggregated daily values for one [DailyRecordKind] over the current and the
/// preceding window of the same length.
@immutable
final class RecordTrendAggregate {
  const RecordTrendAggregate({
    required this.kind,
    required this.points,
    required this.recordedDays,
    required this.mean,
    required this.previousMean,
    required this.delta,
  });

  final DailyRecordKind kind;
  final List<RecordDailyPoint> points;
  final int recordedDays;

  /// Mean over recorded days that carry a comparable numeric value.
  final double? mean;

  /// Mean of the preceding window, over the same valued-day rule.
  final double? previousMean;

  /// `mean - previousMean` when both windows have a valued day.
  final double? delta;

  int get totalDays => points.length;

  /// Fewer than two recorded days cannot support a trend conclusion.
  bool get hasEnoughData => recordedDays >= 2;
}

/// The record-domain mini trend report for one selected date and period.
@immutable
final class RecordTrendReport {
  const RecordTrendReport({
    required this.period,
    required this.windowStart,
    required this.windowEnd,
    required this.previousWindowStart,
    required this.previousWindowEnd,
    required this.aggregates,
  });

  /// Signed-out placeholder: no data and no network request.
  factory RecordTrendReport.empty({
    required RecordTrendPeriod period,
    required DateTime anchor,
  }) {
    final end = _dateOnly(anchor);
    final start = _addDays(end, -(period.days - 1));
    final previousEnd = _addDays(start, -1);
    final previousStart = _addDays(previousEnd, -(period.days - 1));
    return RecordTrendReport(
      period: period,
      windowStart: start,
      windowEnd: end,
      previousWindowStart: previousStart,
      previousWindowEnd: previousEnd,
      aggregates: const [],
    );
  }

  final RecordTrendPeriod period;
  final DateTime windowStart;
  final DateTime windowEnd;
  final DateTime previousWindowStart;
  final DateTime previousWindowEnd;
  final List<RecordTrendAggregate> aggregates;

  bool get allInsufficient =>
      aggregates.isEmpty || aggregates.every((item) => !item.hasEnoughData);

  RecordTrendAggregate? get firstWithData {
    for (final aggregate in aggregates) {
      if (aggregate.recordedDays > 0) return aggregate;
    }
    return null;
  }

  RecordTrendAggregate? aggregateFor(DailyRecordKind kind) {
    for (final aggregate in aggregates) {
      if (aggregate.kind == kind) return aggregate;
    }
    return null;
  }
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);
