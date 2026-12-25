import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:luminous/core/database/daos/extensions/health_extension_cache.dart';
import 'package:luminous/core/database/daos/sync/pending_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Offline-write plumbing shared by the health-extension repositories
/// (`plan` / `labs` / `meds` / `cycle` / `habit`).
///
/// Writes go straight to the generated Lucent client. When a request fails
/// for a transient reason the original HTTP request is serialized into the
/// shared `pending_sync_queue`; the replay handler registered through
/// [registerHealthExtensionSyncHandler] resends it verbatim and invalidates
/// the owning cache prefix so the next read reflects server state.
abstract final class HealthExtensionSync {
  static const planEntityType = 'health_plan';
  static const labEntityType = 'health_lab';
  static const medEntityType = 'health_med';
  static const cycleEntityType = 'health_cycle';
  static const habitEntityType = 'health_habit';

  static const planCachePrefix = 'plans:';
  static const labCachePrefix = 'labs:';
  static const medCachePrefix = 'meds:';
  static const cycleCachePrefix = 'cycle:';
  static const habitCachePrefix = 'habits:';

  static const Map<String, String> _cachePrefixes = <String, String>{
    planEntityType: planCachePrefix,
    labEntityType: labCachePrefix,
    medEntityType: medCachePrefix,
    cycleEntityType: cycleCachePrefix,
    habitEntityType: habitCachePrefix,
  };

  static String? cachePrefixFor(String entityType) =>
      _cachePrefixes[entityType];

  /// Whether [error] is a transient failure a later replay can recover from.
  ///
  /// Semantic rejections (4xx validation, auth, not found) are returned to
  /// the caller untouched instead of being parked in the queue. The transient
  /// status set mirrors the transport retry policy.
  static bool isRetryableFailure(DioException error) {
    final embedded = error.error;
    if (embedded is LucentFailure && embedded.retryable == false) {
      return false;
    }
    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      return const <int>{408, 429, 500, 502, 503, 504}.contains(statusCode);
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.badResponse ||
      DioExceptionType.unknown => false,
    };
  }
}

/// Enqueues one failed health-extension write into the shared pending queue.
///
/// Best-effort: when there is no queue, the failure is not transient, or the
/// local database write fails, only a log is written — the caller still
/// surfaces the original network failure as a Left.
Future<void> enqueueHealthExtensionWriteFailure({
  required PendingSyncDao? pendingSyncDao,
  required SyncWorker? syncWorker,
  required String entityType,
  required String operation,
  required DioException error,
  String? entityId,
}) async {
  if (!HealthExtensionSync.isRetryableFailure(error)) return;
  final queue = pendingSyncDao;
  if (queue == null) return;

  appLog.warning(
    'HealthExtension.$entityType.$operation: network failed, queuing for '
    'sync: $error',
  );
  try {
    await queue.enqueue(
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: _encodeRequest(error.requestOptions),
    );
    unawaited(syncWorker?.flush());
  } catch (enqueueError, stackTrace) {
    // 入队（本地 DB 写）失败不得掩盖原始网络失败：仅记录日志，调用方仍按原
    // 网络失败映射 Left。
    appLog.error(
      'HealthExtension.$entityType.$operation enqueue failed, keeping the '
      'original network failure: $enqueueError',
      stackTrace,
    );
  }
}

/// Registers the replay handler for one health-extension entity type.
///
/// The queued payload is the exact HTTP request captured from the failed
/// [DioException]; replay sends it again through the shared Dio instance and
/// clears the owning cache prefix on success so the next cache-first read
/// fetches the server-confirmed state.
void registerHealthExtensionSyncHandler({
  required SyncWorker syncWorker,
  required Dio dio,
  required HealthExtensionCacheDao cache,
  required String entityType,
}) {
  syncWorker.registerHandler(entityType, (entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final method = payload['method'] as String;
    final path = payload['path'] as String;
    final body = payload['body'];
    final query = payload['query'];

    await dio.request<Object>(
      path,
      data: body,
      queryParameters: query is Map<String, dynamic> ? query : null,
      options: Options(
        method: method,
        contentType: body == null ? null : Headers.jsonContentType,
      ),
    );

    final prefix = HealthExtensionSync.cachePrefixFor(entityType);
    if (prefix == null) return;
    try {
      await cache.removeByPrefix(prefix);
    } catch (cacheError, stackTrace) {
      appLog.warning(
        'HealthExtension sync replay: cache invalidation failed for '
        '$prefix: $cacheError',
        stackTrace,
      );
    }
  });
}

String _encodeRequest(RequestOptions options) {
  final body = _decodeBody(options.data);
  return jsonEncode(<String, dynamic>{
    'method': options.method,
    'path': options.path,
    'body': ?body,
    if (options.queryParameters.isNotEmpty) 'query': options.queryParameters,
  });
}

/// Generated clients hand Dio a JSON-encoded string body; decode it so the
/// queue payload stores structured JSON instead of a double-encoded string.
Object? _decodeBody(Object? data) {
  if (data == null) return null;
  if (data is String) {
    if (data.isEmpty) return null;
    try {
      return jsonDecode(data);
    } catch (decodeError) {
      appLog.warning(
        'HealthExtensionSync: request body is not JSON: $decodeError',
      );
      return data;
    }
  }
  return data;
}
