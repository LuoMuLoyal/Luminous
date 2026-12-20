import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/meds_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_meds.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/repositories/meds.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_meds.g.dart';

@riverpod
MedsRemoteDataSource medsRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).meds;
  return MedsRemoteDataSource(api: api);
}

@riverpod
MedsRepository medsRepository(Ref ref) {
  final cache = ref.watch(healthExtensionCacheDaoProvider);
  final syncWorker = ref.watch(syncWorkerProvider);
  registerHealthExtensionSyncHandler(
    syncWorker: syncWorker,
    dio: ref.watch(lucentDioClientProvider).dio,
    cache: cache,
    entityType: HealthExtensionSync.medEntityType,
  );
  return LucentMedsRepository(
    dataSource: ref.watch(medsRemoteDataSourceProvider),
    cache: cache,
    pendingSyncDao: ref.watch(pendingSyncDaoProvider),
    syncWorker: syncWorker,
  );
}
