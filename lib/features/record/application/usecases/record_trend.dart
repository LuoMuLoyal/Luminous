import 'dart:async';
import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/constants/display_format.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Kinds shown by the inline mini trend card, in product order.
///
/// `medication` is not a [DailyRecordKind]: dose logs live in the medicine
/// domain and are intentionally not part of the record trend.
const List<DailyRecordKind> recordTrendKinds = <DailyRecordKind>[
  DailyRecordKind.symptom,
  DailyRecordKind.water,
  DailyRecordKind.meal,
  DailyRecordKind.sleep,
  DailyRecordKind.mood,
  DailyRecordKind.note,
  DailyRecordKind.vital,
  DailyRecordKind.activity,
];

typedef RecordTrendDayFailureLogger =
    void Function(String date, LucentFailure failure);

/// Loads and aggregates the current and previous trend windows around [anchor].
///
/// Each date reuses the existing per-day `fetchRecords` read (no backend
/// aggregate endpoint yet). Requests run in small batches; a single day's
/// `Left` is logged through [onDayFailed] and treated as unrecorded, matching
/// the dashboard's degrade behaviour. Only when every day in both windows fails
/// does the report fail, so the card can show its retry state.
Future<Either<LucentFailure, RecordTrendReport>> loadRecordTrendReport({
  required DailyRecordRepository repository,
  required DateTime anchor,
  required RecordTrendPeriod period,
  required RecordTrendDayFailureLogger onDayFailed,
}) async {
  final end = _dateOnly(anchor);
  final start = _addDays(end, -(period.days - 1));
  final previousEnd = _addDays(start, -1);
  final previousStart = _addDays(previousEnd, -(period.days - 1));
  final dates = <DateTime>[
    ..._datesBetween(previousStart, previousEnd),
    ..._datesBetween(start, end),
  ];

  final recordsByDate = <String, List<DailyRecordItem>>{};
  LucentFailure? firstFailure;
  var failedDays = 0;

  for (var offset = 0; offset < dates.length; offset += _batchSize) {
    final batch = dates.sublist(
      offset,
      math.min(offset + _batchSize, dates.length),
    );
    final results = await Future.wait(
      batch.map((date) async {
        final dateKey = formatRecordDateKey(date);
        final result = await repository
            .fetchRecords(dateKey, pageSize: _pageSize)
            .run();
        return (dateKey: dateKey, result: result);
      }),
    );
    for (final entry in results) {
      entry.result.fold(
        (failure) {
          failedDays += 1;
          firstFailure ??= failure;
          onDayFailed(entry.dateKey, failure);
        },
        (data) {
          recordsByDate[entry.dateKey] = data.items;
        },
      );
    }
  }

  if (failedDays == dates.length && firstFailure != null) {
    return Left(firstFailure!);
  }

  final aggregates = <RecordTrendAggregate>[
    for (final kind in recordTrendKinds)
      _aggregate(
        kind,
        start: start,
        end: end,
        previousStart: previousStart,
        previousEnd: previousEnd,
        recordsByDate: recordsByDate,
      ),
  ];
  return Right(
    RecordTrendReport(
      period: period,
      windowStart: start,
      windowEnd: end,
      aggregates: aggregates,
    ),
  );
}

const int _batchSize = 10;
const int _pageSize = 200;

RecordTrendAggregate _aggregate(
  DailyRecordKind kind, {
  required DateTime start,
  required DateTime end,
  required DateTime previousStart,
  required DateTime previousEnd,
  required Map<String, List<DailyRecordItem>> recordsByDate,
}) {
  final points = <RecordDailyPoint>[];
  for (final date in _datesBetween(start, end)) {
    final items = recordsByDate[formatRecordDateKey(date)] ?? const [];
    final daily = _aggregateDay(kind, items);
    points.add(
      RecordDailyPoint(
        date: date,
        recorded: daily.recorded,
        value: daily.value,
      ),
    );
  }

  final previousValues = <double>[];
  for (final date in _datesBetween(previousStart, previousEnd)) {
    final items = recordsByDate[formatRecordDateKey(date)] ?? const [];
    final daily = _aggregateDay(kind, items);
    final value = daily.value;
    if (value != null) previousValues.add(value);
  }

  final currentValues = points
      .map((point) => point.value)
      .whereType<double>()
      .toList(growable: false);
  final mean = _meanOf(currentValues);
  final previousMean = _meanOf(previousValues);
  final delta = mean != null && previousMean != null
      ? mean - previousMean
      : null;

  return RecordTrendAggregate(
    kind: kind,
    points: points,
    recordedDays: points.where((point) => point.recorded).length,
    mean: mean,
    previousMean: previousMean,
    delta: delta,
  );
}

({bool recorded, double? value}) _aggregateDay(
  DailyRecordKind kind,
  List<DailyRecordItem> records,
) {
  final matching = records
      .where((record) => record.kind == kind)
      .toList(growable: false);
  if (matching.isEmpty) return (recorded: false, value: null);

  return switch (kind) {
    DailyRecordKind.water => (recorded: true, value: _waterMl(matching)),
    DailyRecordKind.sleep => (recorded: true, value: _sleepHours(matching)),
    DailyRecordKind.meal ||
    DailyRecordKind.vital ||
    DailyRecordKind.mood ||
    DailyRecordKind.symptom ||
    DailyRecordKind.activity ||
    DailyRecordKind.note => (recorded: true, value: matching.length.toDouble()),
  };
}

/// Total millilitres across ml-denominated water records; null when the day
/// only has cup/count records (no invented conversion).
double? _waterMl(List<DailyRecordItem> records) {
  var found = false;
  var total = 0.0;
  for (final record in records) {
    if (record.unit?.trim().toLowerCase() != 'ml') continue;
    final value = double.tryParse(record.value?.trim() ?? '');
    if (value == null || !value.isFinite || value < 0) continue;
    found = true;
    total += value;
  }
  return found ? total : null;
}

/// Total sleep duration in hours from the structured payload, falling back to
/// a numeric record value for legacy/manual rows.
double? _sleepHours(List<DailyRecordItem> records) {
  var minutes = 0.0;
  var foundMinutes = false;
  for (final record in records) {
    final duration = record.payload?['durationMinutes'];
    if (duration is! num || !duration.isFinite || duration <= 0) continue;
    foundMinutes = true;
    minutes += duration.toDouble();
  }
  if (foundMinutes) return minutes / 60;

  for (final record in records) {
    final value = double.tryParse(record.value?.trim() ?? '');
    if (value == null || !value.isFinite || value < 0) continue;
    return value;
  }
  return null;
}

double? _meanOf(List<double> values) {
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}

List<DateTime> _datesBetween(DateTime start, DateTime end) {
  final dates = <DateTime>[];
  var cursor = _dateOnly(start);
  final last = _dateOnly(end);
  while (!cursor.isAfter(last)) {
    dates.add(cursor);
    cursor = _addDays(cursor, 1);
  }
  return dates;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);
