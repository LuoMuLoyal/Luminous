import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/record/data/datasources/labs_remote.dart';
import 'package:luminous/features/record/data/repositories/lucent_labs.dart';
import 'package:luminous/features/record/domain/repositories/labs.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_labs.g.dart';

@riverpod
LabsRemoteDataSource labsRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).labs;
  return LabsRemoteDataSource(api: api);
}

@riverpod
LabsRepository labsRepository(Ref ref) {
  return LucentLabsRepository(
    dataSource: ref.watch(labsRemoteDataSourceProvider),
    cache: ref.watch(healthExtensionCacheDaoProvider),
  );
}
