import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/meds_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_meds.dart';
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
  return LucentMedsRepository(
    dataSource: ref.watch(medsRemoteDataSourceProvider),
    cache: ref.watch(healthExtensionCacheDaoProvider),
  );
}
