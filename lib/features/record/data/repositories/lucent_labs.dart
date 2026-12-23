import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/database/cache_constants.dart';
import 'package:luminous/core/database/daos/extensions/health_extension_cache.dart';
import 'package:luminous/core/database/daos/sync/pending_sync.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/app_log.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/contract/failure.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/record/data/datasources/labs_remote.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/domain/repositories/labs.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Cache-first implementation of [LabsRepository].
///
/// Transient write failures are queued in `pending_sync_queue` for replay.
class LucentLabsRepository implements LabsRepository {
  LucentLabsRepository({
    required this.dataSource,
    required this.cache,
    this.pendingSyncDao,
    this.syncWorker,
  });

  final LabsRemoteDataSource dataSource;
  final HealthExtensionCacheDao cache;
  final PendingSyncDao? pendingSyncDao;
  final SyncWorker? syncWorker;

  DateTime? _lastListRefresh;
  DateTime? _lastTrendRefresh;

  static String _listKey({DateTime? from, DateTime? to, int? limit}) {
    final f = from == null ? 'any' : formatWireDateKey(from);
    final t = to == null ? 'any' : formatWireDateKey(to);
    return 'labs:list:$f:$t:${limit ?? 'default'}';
  }

  static String _itemKey(String id) => 'labs:item:$id';

  static String _trendKey({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  }) {
    final f = from == null ? 'any' : formatWireDateKey(from);
    final t = to == null ? 'any' : formatWireDateKey(to);
    return 'labs:trends:$f:$t:${name ?? 'all'}:${limit ?? 'default'}';
  }

  @override
  TaskEither<LucentFailure, LabReportListData> listLabs({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key = _listKey(from: from, to: to, limit: limit);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.LabListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshListInBackground(from: from, to: to, limit: limit, key: key);
          return _mapList(dto);
        } catch (e, st) {
          appLog.warning('Lab list cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.listLabs(from: from, to: to, limit: limit);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, LabReport> createLab(CreateLabInput input) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.createLab(_toCreateRequest(input));
        await cache.removeByPrefix(HealthExtensionSync.labCachePrefix);
        return _mapReport(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'create');
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, LabReport> getLab(String id) {
    return TaskEither.tryCatch(() async {
      final key = _itemKey(id);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.LabReportResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          return _mapReport(dto);
        } catch (e, st) {
          appLog.warning('Lab report cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.getLab(id);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapReport(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, LabReport> updateLab(
    String id,
    UpdateLabInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.updateLab(
          id,
          _FullUpdateLabRequest(
            title: input.title,
            type: input.type,
            lab: input.lab,
            occurredAt: formatWireDateKey(input.occurredAt),
            note: input.note,
            source_: input.source,
            results: input.results.map(_toUpdateResult).toList(growable: false),
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.labCachePrefix);
        return _mapReport(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'update', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteLab(String id) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteLab(id);
        await cache.removeByPrefix(HealthExtensionSync.labCachePrefix);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'delete', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  Future<void> _enqueueWriteFailure(
    DioException error, {
    required String operation,
    String? entityId,
  }) {
    return enqueueHealthExtensionWriteFailure(
      pendingSyncDao: pendingSyncDao,
      syncWorker: syncWorker,
      entityType: HealthExtensionSync.labEntityType,
      operation: operation,
      entityId: entityId,
      error: error,
    );
  }

  @override
  TaskEither<LucentFailure, LabTrendData> listLabTrends({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key = _trendKey(from: from, to: to, name: name, limit: limit);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.LabTrendResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshTrendsInBackground(
            from: from,
            to: to,
            name: name,
            limit: limit,
            key: key,
          );
          return _mapTrends(dto);
        } catch (e, st) {
          appLog.warning('Lab trends cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.listLabTrends(
        from: from,
        to: to,
        name: name,
        limit: limit,
      );
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapTrends(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  void _refreshListInBackground({
    required DateTime? from,
    required DateTime? to,
    required int? limit,
    required String key,
  }) {
    final now = DateTime.now();
    final last = _lastListRefresh;
    if (last != null && now.difference(last) < backgroundRefreshThrottle) {
      return;
    }
    _lastListRefresh = now;
    unawaited(
      Future(() async {
        try {
          final dto = await dataSource.listLabs(
            from: from,
            to: to,
            limit: limit,
          );
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Lab list background refresh failed: $e');
        }
      }),
    );
  }

  void _refreshTrendsInBackground({
    required DateTime? from,
    required DateTime? to,
    required String? name,
    required int? limit,
    required String key,
  }) {
    final now = DateTime.now();
    final last = _lastTrendRefresh;
    if (last != null && now.difference(last) < backgroundRefreshThrottle) {
      return;
    }
    _lastTrendRefresh = now;
    unawaited(
      Future(() async {
        try {
          final dto = await dataSource.listLabTrends(
            from: from,
            to: to,
            name: name,
            limit: limit,
          );
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Lab trends background refresh failed: $e');
        }
      }),
    );
  }

  lucent.CreateLabRequest _toCreateRequest(CreateLabInput input) {
    return lucent.CreateLabRequest(
      title: input.title,
      type: input.type,
      lab: input.lab,
      occurredAt: formatWireDateKey(input.occurredAt),
      note: input.note,
      source_: input.source,
      results: input.results?.map(_toCreateResult).toList(growable: false),
    );
  }

  lucent.CreateLabRequestResults _toCreateResult(LabResultInput input) {
    return lucent.CreateLabRequestResults(
      name: input.name,
      value: input.value,
      text: input.text,
      unit: input.unit,
      low: input.low,
      high: input.high,
      rangeText: input.rangeText,
      flag: _toCreateFlag(input.flag),
      position: input.position,
    );
  }

  lucent.UpdateLabRequestResults _toUpdateResult(LabResultInput input) {
    return _FullUpdateLabResultRequest(
      name: input.name,
      value: input.value,
      text: input.text,
      unit: input.unit,
      low: input.low,
      high: input.high,
      rangeText: input.rangeText,
      flag: _toUpdateFlag(input.flag),
      position: input.position,
    );
  }

  lucent.CreateLabRequestResultsFlagEnum? _toCreateFlag(LabResultFlag? flag) =>
      switch (flag) {
        null => null,
        LabResultFlag.low => lucent.CreateLabRequestResultsFlagEnum.low,
        LabResultFlag.normal => lucent.CreateLabRequestResultsFlagEnum.normal,
        LabResultFlag.high => lucent.CreateLabRequestResultsFlagEnum.high,
        LabResultFlag.unknown => lucent.CreateLabRequestResultsFlagEnum.unknown,
      };

  lucent.UpdateLabRequestResultsFlagEnum? _toUpdateFlag(LabResultFlag? flag) =>
      switch (flag) {
        null => null,
        LabResultFlag.low => lucent.UpdateLabRequestResultsFlagEnum.low,
        LabResultFlag.normal => lucent.UpdateLabRequestResultsFlagEnum.normal,
        LabResultFlag.high => lucent.UpdateLabRequestResultsFlagEnum.high,
        LabResultFlag.unknown => lucent.UpdateLabRequestResultsFlagEnum.unknown,
      };

  LabResultFlag _fromResponseFlag(
    lucent.LabReportResponseResultsFlagEnum flag,
  ) {
    return switch (flag) {
      lucent.LabReportResponseResultsFlagEnum.low => LabResultFlag.low,
      lucent.LabReportResponseResultsFlagEnum.normal => LabResultFlag.normal,
      lucent.LabReportResponseResultsFlagEnum.high => LabResultFlag.high,
      lucent.LabReportResponseResultsFlagEnum.unknown => LabResultFlag.unknown,
      lucent.LabReportResponseResultsFlagEnum.unknownDefaultOpenApi =>
        LabResultFlag.unknown,
    };
  }

  LabResultFlag _fromTrendFlag(
    lucent.LabTrendResponseSeriesPointsFlagEnum flag,
  ) {
    return switch (flag) {
      lucent.LabTrendResponseSeriesPointsFlagEnum.low => LabResultFlag.low,
      lucent.LabTrendResponseSeriesPointsFlagEnum.normal =>
        LabResultFlag.normal,
      lucent.LabTrendResponseSeriesPointsFlagEnum.high => LabResultFlag.high,
      lucent.LabTrendResponseSeriesPointsFlagEnum.unknown =>
        LabResultFlag.unknown,
      lucent.LabTrendResponseSeriesPointsFlagEnum.unknownDefaultOpenApi =>
        LabResultFlag.unknown,
    };
  }

  LabReportListData _mapList(lucent.LabListResponse dto) => LabReportListData(
    items: dto.items
        .map(
          (item) => LabReportSummary(
            id: item.id,
            title: item.title,
            type: item.type,
            lab: item.lab,
            occurredAt: parseDateTimeOrEpoch(item.occurredAt),
            source: item.source_,
            resultCount: item.resultCount.toInt(),
            createdAt: parseDateTimeOrEpoch(item.createdAt),
            updatedAt: parseDateTimeOrEpoch(item.updatedAt),
          ),
        )
        .toList(growable: false),
    total: dto.total.toInt(),
  );

  LabReport _mapReport(lucent.LabReportResponse dto) => LabReport(
    id: dto.id,
    title: dto.title,
    type: dto.type,
    lab: dto.lab,
    occurredAt: parseDateTimeOrEpoch(dto.occurredAt),
    note: dto.note,
    source: dto.source_,
    results: dto.results
        .map(
          (r) => LabResult(
            id: r.id,
            name: r.name,
            value: r.value?.toDouble(),
            text: r.text,
            unit: r.unit,
            low: r.low?.toDouble(),
            high: r.high?.toDouble(),
            rangeText: r.rangeText,
            flag: _fromResponseFlag(r.flag),
            position: r.position.toInt(),
          ),
        )
        .toList(growable: false),
    createdAt: parseDateTimeOrEpoch(dto.createdAt),
    updatedAt: parseDateTimeOrEpoch(dto.updatedAt),
  );

  LabTrendData _mapTrends(lucent.LabTrendResponse dto) => LabTrendData(
    series: dto.series
        .map(
          (s) => LabTrendSeries(
            name: s.name,
            unit: s.unit,
            points: s.points
                .map(
                  (p) => LabTrendPoint(
                    reportId: p.reportId,
                    occurredAt: parseDateTimeOrEpoch(p.occurredAt),
                    value: p.value.toDouble(),
                    flag: _fromTrendFlag(p.flag),
                    low: p.low?.toDouble(),
                    high: p.high?.toDouble(),
                    rangeText: p.rangeText,
                    delta: p.delta?.toDouble(),
                    deltaPct: p.deltaPct?.toDouble(),
                  ),
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false),
    total: dto.total.toInt(),
  );
}

/// Generated request extension that sends explicit nulls so nullable report
/// fields can be cleared by the PATCH endpoint.
class _FullUpdateLabRequest extends lucent.UpdateLabRequest {
  _FullUpdateLabRequest({
    required super.title,
    super.type,
    super.lab,
    required super.occurredAt,
    super.note,
    super.source_,
    super.results,
  });

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'type': type,
    'lab': lab,
    'occurredAt': occurredAt,
    'note': note,
    'source': source_,
    if (results != null)
      'results': results!
          .map((result) => result.toJson())
          .toList(growable: false),
  };
}

/// Generated request extension keeping explicit nulls on nullable result
/// fields while omitting enum/position keys that do not accept null.
class _FullUpdateLabResultRequest extends lucent.UpdateLabRequestResults {
  _FullUpdateLabResultRequest({
    required super.name,
    super.value,
    super.text,
    super.unit,
    super.low,
    super.high,
    super.rangeText,
    super.flag,
    super.position,
  });

  @override
  Map<String, dynamic> toJson() {
    final flagValue = flag;
    return <String, dynamic>{
      'name': name,
      'value': value,
      'text': text,
      'unit': unit,
      'low': low,
      'high': high,
      'rangeText': rangeText,
      if (flagValue != null) 'flag': flagValue.value,
      if (position != null) 'position': position,
    };
  }
}
