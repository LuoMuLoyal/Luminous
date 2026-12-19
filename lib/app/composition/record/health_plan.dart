import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/plans_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_plan.dart';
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
  return LucentPlanRepository(
    dataSource: ref.watch(plansRemoteDataSourceProvider),
    cache: ref.watch(healthExtensionCacheDaoProvider),
  );
}
