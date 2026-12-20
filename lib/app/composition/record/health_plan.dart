import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/plans_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_plan.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/repositories/plan.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_plan.g.dart';

@riverpod
PlansRemoteDataSource plansRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).plans;
  return PlansRemoteDataSource(api: api);
}

@riverpod
PlanRepository planRepository(Ref ref) {
  final cache = ref.watch(healthExtensionCacheDaoProvider);
  final syncWorker = ref.watch(syncWorkerProvider);
  registerHealthExtensionSyncHandler(
    syncWorker: syncWorker,
    dio: ref.watch(lucentDioClientProvider).dio,
    cache: cache,
    entityType: HealthExtensionSync.planEntityType,
  );
  return LucentPlanRepository(
    dataSource: ref.watch(plansRemoteDataSourceProvider),
    cache: cache,
    pendingSyncDao: ref.watch(pendingSyncDaoProvider),
    syncWorker: syncWorker,
  );
}
