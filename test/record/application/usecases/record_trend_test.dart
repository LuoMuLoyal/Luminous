import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/application/usecases/record_trend.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/shared/domain/failure.dart';

void main() {
  group('loadRecordTrendReport', () {
    test('aggregates water ml, keeps gaps distinct from zero', () async {
      final repo = _RangeFakeRepository(
        recordsByDate: {
          '2026-07-01': [_water('2026-07-01', '250', 'ml')],
          '2026-07-02': [
            _record(
              'c-1',
              DailyRecordKind.water,
              '2026-07-02',
              value: '1',
              unit: 'cup',
            ),
          ],
          '2026-07-03': [_water('2026-07-03', '500', 'ml')],
          '2026-07-07': [_water('2026-07-07', '100', 'ml')],
          '2026-06-25': [_water('2026-06-25', '250', 'ml')],
          '2026-06-26': [_water('2026-06-26', '250', 'ml')],
        },
      );

      final result = await loadRecordTrendReport(
        repository: repo,
        anchor: DateTime(2026, 7, 7),
        period: RecordTrendPeriod.week,
        onDayFailed: (_, _) {},
      );

      final report = result.fold(
        (failure) => fail('unexpected $failure'),
        (r) => r,
      );
      expect(report.period, RecordTrendPeriod.week);
      expect(report.windowStart, DateTime(2026, 7, 1));
      expect(report.windowEnd, DateTime(2026, 7, 7));
      expect(report.aggregates.map((a) => a.kind), recordTrendKinds);

      final water = report.aggregateFor(DailyRecordKind.water)!;
      expect(water.recordedDays, 4);
      expect(water.totalDays, 7);
      expect(water.points[1].recorded, isTrue);
      expect(
        water.points[1].value,
        isNull,
        reason: 'cup-only day has no ml value',
      );
      expect(water.points[2].recorded, isTrue);
      expect(water.points[2].value, 500);
      expect(water.points[3].recorded, isFalse);
      expect(
        water.points[3].value,
        isNull,
        reason: 'unrecorded day is a gap, not zero',
      );
      expect(water.mean, closeTo(850 / 3, 0.001));
      expect(water.previousMean, closeTo(250, 0.001));
      expect(water.delta, closeTo(850 / 3 - 250, 0.001));

      final sleep = report.aggregateFor(DailyRecordKind.sleep)!;
      expect(sleep.recordedDays, 0);
      expect(sleep.mean, isNull);
      expect(report.allInsufficient, isFalse);
      expect(report.firstWithData?.kind, DailyRecordKind.water);
    });

    test('sums structured sleep minutes and counts other kinds', () async {
      final repo = _RangeFakeRepository(
        recordsByDate: {
          '2026-07-01': [
            _record(
              's-1',
              DailyRecordKind.sleep,
              '2026-07-01',
              payload: {'durationMinutes': 420},
            ),
            _meal('m-1', '2026-07-01'),
            _meal('m-2', '2026-07-01'),
            _record('mood-1', DailyRecordKind.mood, '2026-07-01'),
          ],
          '2026-07-02': [
            _record(
              's-2',
              DailyRecordKind.sleep,
              '2026-07-02',
              payload: {'durationMinutes': 450},
            ),
          ],
        },
      );

      final result = await loadRecordTrendReport(
        repository: repo,
        anchor: DateTime(2026, 7, 2),
        period: RecordTrendPeriod.week,
        onDayFailed: (_, _) {},
      );

      final report = result.fold(
        (failure) => fail('unexpected $failure'),
        (r) => r,
      );
      final sleep = report.aggregateFor(DailyRecordKind.sleep)!;
      expect(sleep.recordedDays, 2);
      expect(sleep.mean, closeTo(7.25, 0.001));
      expect(report.aggregateFor(DailyRecordKind.meal)!.mean, 2);
      expect(report.aggregateFor(DailyRecordKind.mood)!.mean, 1);
      expect(report.aggregateFor(DailyRecordKind.note)!.recordedDays, 0);
    });

    test(
      'degrades a failed day to unrecorded but reports all-failed',
      () async {
        final failed = <String>[];
        final repo = _RangeFakeRepository(
          failDates: {
            '2026-07-01',
            '2026-06-24',
            '2026-06-25',
            '2026-06-26',
            '2026-06-27',
            '2026-06-28',
            '2026-06-29',
            '2026-06-30',
            '2026-07-02',
            '2026-07-03',
            '2026-07-04',
            '2026-07-05',
            '2026-07-06',
            '2026-07-07',
          },
        );

        final result = await loadRecordTrendReport(
          repository: repo,
          anchor: DateTime(2026, 7, 7),
          period: RecordTrendPeriod.week,
          onDayFailed: (date, _) => failed.add(date),
        );

        expect(result.isLeft(), isTrue);
        expect(failed, hasLength(14));

        final partialRepo = _RangeFakeRepository(failDates: {'2026-07-01'});
        final partial = await loadRecordTrendReport(
          repository: partialRepo,
          anchor: DateTime(2026, 7, 7),
          period: RecordTrendPeriod.week,
          onDayFailed: (_, _) {},
        );
        final report = partial.fold(
          (failure) => fail('unexpected $failure'),
          (r) => r,
        );
        expect(report.aggregates.every((a) => a.recordedDays == 0), isTrue);
        expect(report.allInsufficient, isTrue);
      },
    );
  });
}

class _RangeFakeRepository implements DailyRecordRepository {
  _RangeFakeRepository({
    this.recordsByDate = const {},
    this.failDates = const {},
  });

  final Map<String, List<DailyRecordItem>> recordsByDate;
  final Set<String> failDates;

  @override
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) {
    if (failDates.contains(date)) {
      return TaskEither.left(
        LucentFailure.network(
          message: 'offline',
          networkErrorCode: NetworkErrorCode.connectionError,
        ),
      );
    }
    final items = (recordsByDate[date] ?? const <DailyRecordItem>[])
        .where((item) => kind == null || item.kind.name == kind)
        .toList(growable: false);
    return TaskEither.right(
      DailyRecordListData(items: items, total: items.length),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DailyRecordItem _record(
  String id,
  DailyRecordKind kind,
  String date, {
  String? value,
  String? unit,
  Map<String, dynamic>? payload,
}) {
  return DailyRecordItem(
    id: id,
    kind: kind,
    occurredAt: date,
    value: value,
    unit: unit,
    payload: payload,
    createdAt: '${date}T00:00:00.000Z',
    updatedAt: '${date}T00:00:00.000Z',
  );
}

DailyRecordItem _water(String date, String value, String unit) => _record(
  'water-$date',
  DailyRecordKind.water,
  date,
  value: value,
  unit: unit,
);

DailyRecordItem _meal(String id, String date) =>
    _record(id, DailyRecordKind.meal, date);
