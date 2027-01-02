import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/health_context/data/datasources/snapshot.dart';
import 'package:luminous/features/health_context/data/mappers/health_context.dart';
import 'package:luminous/features/health_context/data/repositories/lucent.dart';
import 'package:luminous/features/health_context/data/utils/health_context_snapshot_codec.dart';
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// 这里**不** re-export `healthContextSnapshotProvider`：`snapshot/health_context.dart`
// 需要本文件装配出来的 `healthContextRepositoryProvider`，若本文件再 export 它，
// 两个文件互指成环（arch_guard）。需要快照 provider 的调用方直接引
// `package:luminous/app/composition/snapshot/health_context.dart`。

part 'health_context.g.dart';

@riverpod
HealthContextMapper healthContextMapper(Ref ref) {
  return HealthContextMapper();
}

@riverpod
HealthContextRemoteDataSource healthContextRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).userHealthContext;
  final dio = ref.watch(lucentDioClientProvider).dio;
  return HealthContextRemoteDataSource(api: api, dio: dio);
}

HealthContextRepository createHostHealthContextRepository(
  Ref ref, {
  bool watch = true,
}) {
  final dataSource = watch
      ? ref.watch(healthContextRemoteDataSourceProvider)
      : ref.read(healthContextRemoteDataSourceProvider);
  final mapper = watch
      ? ref.watch(healthContextMapperProvider)
      : ref.read(healthContextMapperProvider);
  final dao = watch
      ? ref.watch(healthContextDaoProvider)
      : ref.read(healthContextDaoProvider);
  final pendingSyncDao = watch
      ? ref.watch(pendingSyncDaoProvider)
      : ref.read(pendingSyncDaoProvider);
  final syncWorker = watch
      ? ref.watch(syncWorkerProvider)
      : ref.read(syncWorkerProvider);
  final dio =
      (watch
              ? ref.watch(lucentDioClientProvider)
              : ref.read(lucentDioClientProvider))
          .dio;
  // Register replay handler for health_context entity type.
  // Replays the original HTTP request, then refreshes the cache by
  // fetching the full snapshot from the network.
  syncWorker.registerHandler('health_context', (entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final method = payload['method'] as String;
    final path = payload['path'] as String;
    final body = payload['body'] as Map<String, dynamic>?;
    await dio.request<Object>(
      path,
      data: body,
      options: Options(method: method, contentType: Headers.jsonContentType),
    );
    // After successful replay, refresh the cache.
    try {
      final dto = await dataSource.fetchHealthContext();
      final snapshot = mapper.fromDto(dto);
      await dao.replace(HealthContextSnapshotCodec.encode(snapshot));
    } catch (e) {
      appLog.warning('HealthContext sync replay: cache refresh failed: $e');
    }
  });
  return LucentHealthContextRepository(
    dataSource: dataSource,
    mapper: mapper,
    dao: dao,
    pendingSyncDao: pendingSyncDao,
    syncWorker: syncWorker,
  );
}

@riverpod
HealthContextRepository healthContextRepository(Ref ref) =>
    createHostHealthContextRepository(ref);
