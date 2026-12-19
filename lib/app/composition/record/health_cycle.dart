import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/cycle_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_cycle.dart';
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
  return LucentCycleRepository(
    dataSource: ref.watch(cycleRemoteDataSourceProvider),
    cache: ref.watch(healthExtensionCacheDaoProvider),
  );
}
