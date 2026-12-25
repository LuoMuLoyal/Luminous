import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/health_extension_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/habit/data/datasources/remote.dart';
import 'package:luminous/features/habit/data/repositories/lucent.dart';
import 'package:luminous/features/habit/domain/repositories/habit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_habit.g.dart';

@riverpod
HabitRemoteDataSource habitRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).habit;
  return HabitRemoteDataSource(api: api);
}

@riverpod
HabitRepository habitRepository(Ref ref) {
  final cache = ref.watch(healthExtensionCacheDaoProvider);
  final syncWorker = ref.watch(syncWorkerProvider);
  registerHealthExtensionSyncHandler(
    syncWorker: syncWorker,
    dio: ref.watch(lucentDioClientProvider).dio,
    cache: cache,
    entityType: HealthExtensionSync.habitEntityType,
  );
  return LucentHabitRepository(
    dataSource: ref.watch(habitRemoteDataSourceProvider),
    cache: cache,
    pendingSyncDao: ref.watch(pendingSyncDaoProvider),
    syncWorker: syncWorker,
  );
}
