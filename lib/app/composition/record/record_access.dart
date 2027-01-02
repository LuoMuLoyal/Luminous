import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/record/data/datasources/meal_remote.dart';
import 'package:luminous/features/record/data/datasources/record.dart';
import 'package:luminous/features/record/data/repositories/lucent_daily.dart';
import 'package:luminous/features/record/data/repositories/lucent_trend.dart';
import 'package:luminous/features/record/data/sync/daily_record_sync.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'record_access.g.dart';

@riverpod
DailyRecordRemoteDataSource dailyRecordRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).dailyRecords;
  final dio = ref.watch(lucentDioClientProvider).dio;
  return DailyRecordRemoteDataSource(api: api, dio: dio);
}

final mealRemoteDataSourceProvider = Provider<MealRemoteDataSource>((ref) {
  return MealRemoteDataSource(api: ref.watch(lucentClientProvider).meal);
});

DailyRecordRepository createHostDailyRecordRepository(
  Ref ref, {
  bool watch = true,
}) {
  final dataSource = watch
      ? ref.watch(dailyRecordRemoteDataSourceProvider)
      : ref.read(dailyRecordRemoteDataSourceProvider);
  final dao = watch
      ? ref.watch(dailyRecordDaoProvider)
      : ref.read(dailyRecordDaoProvider);
  final summaryDao = watch
      ? ref.watch(dailyRecordSummaryDaoProvider)
      : ref.read(dailyRecordSummaryDaoProvider);
  final pendingSyncDao = watch
      ? ref.watch(pendingSyncDaoProvider)
      : ref.read(pendingSyncDaoProvider);
  final syncWorker = watch
      ? ref.watch(syncWorkerProvider)
      : ref.read(syncWorkerProvider);

  // Register replay handler for daily_record entity type
  registerDailyRecordSyncHandler(
    syncWorker: syncWorker,
    dio: dataSource.dio,
    dataSource: dataSource,
    dao: dao,
    summaryDao: summaryDao,
  );

  return LucentDailyRecordRepository(
    dataSource: dataSource,
    dao: dao,
    summaryDao: summaryDao,
    pendingSyncDao: pendingSyncDao,
    syncWorker: syncWorker,
  );
}

@riverpod
DailyRecordRepository dailyRecordRepository(Ref ref) =>
    createHostDailyRecordRepository(ref);

/// Server-backed trend reads reuse the same typed remote data source as the
/// daily-record write path.
final dailyRecordTrendRepositoryProvider = Provider<DailyRecordTrendRepository>(
  (ref) {
    return LucentRecordTrendRepository(
      dataSource: ref.watch(dailyRecordRemoteDataSourceProvider),
    );
  },
);

@Riverpod(keepAlive: true)
Future<DailyRecordItem> dailyRecordDetail(Ref ref, String id) async {
  final result = await ref
      .watch(dailyRecordRepositoryProvider)
      .get(id)
      .run()
      .timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw LucentFailure.network(
          message: NetworkErrorCode.receiveTimeout.name,
          networkErrorCode: NetworkErrorCode.receiveTimeout,
        ),
      );
  // Left 投影到 AsyncValue.error。
  return result.fold((failure) => throw failure, (value) => value);
}

/// Fetches the full daily-record list for [date] (formatted as a local date
/// key), used by the record detail page for adjacent-record navigation and
/// same-day water aggregation.
final dailyRecordListForDateProvider =
    FutureProvider.family<DailyRecordListData, DateTime>((ref, date) async {
      final result = await ref
          .watch(dailyRecordRepositoryProvider)
          .fetchRecords(_localDateKey(date), pageSize: 200)
          .run();
      // Left 投影到 AsyncValue.error。
      return result.fold((failure) => throw failure, (data) => data);
    });

/// Formats [date] as `yyyy-MM-dd` in local time, matching the daily-record
/// wire contract.
String _localDateKey(DateTime date) {
  final d = DateTime(date.year, date.month, date.day);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
