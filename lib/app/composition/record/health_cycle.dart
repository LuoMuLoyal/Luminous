import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/cycle_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_cycle.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/repositories/cycle.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_cycle.g.dart';

@riverpod
CycleRemoteDataSource cycleRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).cycle;
  return CycleRemoteDataSource(api: api);
}

@riverpod
CycleRepository cycleRepository(Ref ref) {
  final cache = ref.watch(healthExtensionCacheDaoProvider);
  final syncWorker = ref.watch(syncWorkerProvider);
  registerHealthExtensionSyncHandler(
    syncWorker: syncWorker,
    dio: ref.watch(lucentDioClientProvider).dio,
    cache: cache,
    entityType: HealthExtensionSync.cycleEntityType,
  );
  return LucentCycleRepository(
    dataSource: ref.watch(cycleRemoteDataSourceProvider),
    cache: cache,
    pendingSyncDao: ref.watch(pendingSyncDaoProvider),
    syncWorker: syncWorker,
  );
}
