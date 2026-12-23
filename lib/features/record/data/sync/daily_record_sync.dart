import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:luminous/core/database/daos/records/daily_record.dart';
import 'package:luminous/core/database/daos/records/daily_record_summary.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/features/record/data/datasources/record.dart';

/// Shared queue entity type for daily-record offline replay.
const String dailyRecordSyncEntityType = 'daily_record';

/// Serializes the failed [RequestOptions] verbatim so replay sends the exact
/// request the data source built (body already includes attachment metadata,
/// update only the changed keys, delete has no body).
///
/// Throws when the request cannot be replayed completely, so callers refuse to
/// enqueue a partial write.
String encodeDailyRecordRequest(RequestOptions options) {
  final method = options.method.trim();
  final path = options.path.trim();
  if (method.isEmpty || path.isEmpty) {
    throw const FormatException(
      'Daily record request is missing method or path.',
    );
  }
  final body = _decodeBody(options.data);
  if ((method == 'POST' || method == 'PATCH') &&
      (body == null || (body is Map && body.isEmpty))) {
    throw const FormatException(
      'Daily record write request is missing its body.',
    );
  }
  return jsonEncode(<String, dynamic>{
    'method': method,
    'path': path,
    'body': ?body,
    if (options.queryParameters.isNotEmpty) 'query': options.queryParameters,
  });
}

/// Registers the daily-record replay handler on [syncWorker].
///
/// Replays the captured HTTP request verbatim through [dio], then syncs the
/// local cache from the server-confirmed response (create/update) or removes
/// the local row (delete). Any failure throws before local data is touched,
/// so the worker records a retry/failure without deleting the cached record.
void registerDailyRecordSyncHandler({
  required SyncWorker syncWorker,
  required Dio dio,
  required DailyRecordRemoteDataSource dataSource,
  required DailyRecordDao dao,
  DailyRecordSummaryDao? summaryDao,
}) {
  syncWorker.registerHandler(dailyRecordSyncEntityType, (entry) async {
    final entityId = entry.entityId;
    if (entityId == null || entityId.isEmpty) {
      throw const FormatException(
        'daily_record pending entry is missing its entityId',
      );
    }

    final payload = _decodePayload(entry.payload);
    final method = payload['method'];
    final path = payload['path'];
    if (method is! String ||
        method.isEmpty ||
        path is! String ||
        path.isEmpty) {
      throw const FormatException(
        'daily_record pending entry is missing method or path',
      );
    }
    final body = payload['body'];
    final query = payload['query'];

    final response = await dio.request<Object>(
      path,
      data: body,
      queryParameters: query is Map<String, dynamic> ? query : null,
      options: Options(
        method: method,
        contentType: body == null ? null : Headers.jsonContentType,
      ),
    );

    switch (entry.operation) {
      case 'create':
        final remote = dataSource.parseItemResponse(response.data);
        await dao.confirmSync(entityId, jsonEncode(remote.toJson()));
        await summaryDao?.invalidateAll();
      case 'update':
        final remote = dataSource.parseItemResponse(response.data);
        await dao.updateData(entityId, jsonEncode(remote.toJson()));
        await summaryDao?.invalidateAll();
      case 'delete':
        if (response.statusCode != 204) {
          appLog.error(
            'daily_record sync replay: delete returned ${response.statusCode}',
          );
          throw LucentFailure.network(
            message: 'Daily record delete returned ${response.statusCode}.',
            networkErrorCode: NetworkErrorCode.badResponse,
            cause: response.statusCode,
          );
        }
        await dao.deleteById(entityId);
        await summaryDao?.invalidateAll();
      default:
        throw FormatException(
          'daily_record pending entry has unknown operation: '
          '${entry.operation}',
        );
    }
  });
}

Map<String, dynamic> _decodePayload(String raw) {
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    throw const FormatException('daily_record payload is not valid JSON');
  }
  if (decoded is! Map) {
    throw const FormatException('daily_record payload is not a JSON object');
  }
  return decoded.map((key, value) => MapEntry(key.toString(), value));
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
      appLog.warning('DailyRecordSync: request body is not JSON: $decodeError');
      return data;
    }
  }
  if (data is Map) {
    return data.map((key, value) => MapEntry(key.toString(), value));
  }
  return data;
}
