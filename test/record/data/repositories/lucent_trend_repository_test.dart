import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/data/repositories/lucent_trend.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyRecordRemoteDataSource extends Mock
    implements DailyRecordRemoteDataSource {}

void main() {
  late _MockDailyRecordRemoteDataSource dataSource;
  late LucentRecordTrendRepository repository;

  final report = RecordTrendReport(
    period: RecordTrendPeriod.week,
    windowStart: DateTime(2026, 7, 1),
    windowEnd: DateTime(2026, 7, 7),
    previousWindowStart: DateTime(2026, 6, 24),
    previousWindowEnd: DateTime(2026, 6, 30),
    aggregates: const [],
  );

  setUpAll(() {
    registerFallbackValue(RecordTrendPeriod.week);
  });

  setUp(() {
    dataSource = _MockDailyRecordRemoteDataSource();
    repository = LucentRecordTrendRepository(dataSource: dataSource);
  });

  test('formats the selected day key and forwards the period', () async {
    when(
      () => dataSource.fetchTrends(
        date: '2026-07-07',
        period: RecordTrendPeriod.week,
      ),
    ).thenAnswer((_) async => report);

    final result = await repository
        .fetchTrends(date: DateTime(2026, 7, 7), period: RecordTrendPeriod.week)
        .run();

    final value = result.fold(
      (failure) => fail('unexpected $failure'),
      (value) => value,
    );
    expect(value, same(report));
    verify(
      () => dataSource.fetchTrends(
        date: '2026-07-07',
        period: RecordTrendPeriod.week,
      ),
    ).called(1);
  });

  test('maps transport errors into a network LucentFailure Left', () async {
    when(
      () => dataSource.fetchTrends(
        date: any(named: 'date'),
        period: any(named: 'period'),
      ),
    ).thenAnswer(
      (_) async => throw DioException(
        requestOptions: RequestOptions(path: '/api/v1/user/record/trends'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repository
        .fetchTrends(
          date: DateTime(2026, 7, 7),
          period: RecordTrendPeriod.month,
        )
        .run();

    final failure = result.fold(
      (failure) => failure,
      (value) => fail('expected Left, got $value'),
    );
    expect(failure.kind, LucentFailureKind.network);
    expect(failure.networkErrorCode, NetworkErrorCode.connectionError);
  });
}
