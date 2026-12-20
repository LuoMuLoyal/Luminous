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
import 'package:luminous/features/record/data/datasources/cycle_remote.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/domain/repositories/cycle.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Cache-first implementation of [CycleRepository].
///
/// Transient write failures are queued in `pending_sync_queue` for replay.
class LucentCycleRepository implements CycleRepository {
  LucentCycleRepository({
    required this.dataSource,
    required this.cache,
    this.pendingSyncDao,
    this.syncWorker,
  });

  final CycleRemoteDataSource dataSource;
  final HealthExtensionCacheDao cache;
  final PendingSyncDao? pendingSyncDao;
  final SyncWorker? syncWorker;

  DateTime? _lastListRefresh;

  static String _listKey({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) =>
      'cycle:list:${formatWireDateKey(from)}:${formatWireDateKey(to)}:${limit ?? 'default'}';

  static String _itemKey(String id) => 'cycle:item:$id';

  @override
  TaskEither<LucentFailure, CycleListData> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key = _listKey(from: from, to: to, limit: limit);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.CycleListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshListInBackground(from: from, to: to, limit: limit, key: key);
          return _mapList(dto);
        } catch (e, st) {
          appLog.warning('Cycle list cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.listCycle(from: from, to: to, limit: limit);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, CycleEntry> createCycle(CreateCycleInput input) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.createCycle(
          lucent.CreateCycleRequest(
            date: formatWireDateKey(input.date),
            type: _toCreateType(input.type),
            flow: _toCreateFlow(input.flow),
            symptoms: input.symptoms,
            predicted: input.predicted,
            uncertain: input.uncertain,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.cycleCachePrefix);
        return _mapEntry(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'create');
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, CycleEntry> getCycle(String id) {
    return TaskEither.tryCatch(() async {
      final key = _itemKey(id);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.CycleResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          return _mapEntry(dto);
        } catch (e, st) {
          appLog.warning('Cycle item cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.getCycle(id);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapEntry(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, CycleEntry> updateCycle(
    String id,
    UpdateCycleInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.updateCycle(
          id,
          _FullUpdateCycleRequest(
            date: formatWireDateKey(input.date),
            type: _toUpdateType(input.type),
            flow: input.flow == null ? null : _toUpdateFlow(input.flow!),
            symptoms: input.symptoms,
            predicted: input.predicted,
            uncertain: input.uncertain,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.cycleCachePrefix);
        return _mapEntry(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'update', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteCycle(String id) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteCycle(id);
        await cache.removeByPrefix(HealthExtensionSync.cycleCachePrefix);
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
      entityType: HealthExtensionSync.cycleEntityType,
      operation: operation,
      entityId: entityId,
      error: error,
    );
  }

  void _refreshListInBackground({
    required DateTime from,
    required DateTime to,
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
          final dto = await dataSource.listCycle(
            from: from,
            to: to,
            limit: limit,
          );
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Cycle list background refresh failed: $e');
        }
      }),
    );
  }

  lucent.CreateCycleRequestTypeEnum _toCreateType(CycleEntryType type) =>
      switch (type) {
        CycleEntryType.period => lucent.CreateCycleRequestTypeEnum.period,
        CycleEntryType.symptoms => lucent.CreateCycleRequestTypeEnum.symptoms,
        CycleEntryType.intimacy => lucent.CreateCycleRequestTypeEnum.intimacy,
        CycleEntryType.fertile => lucent.CreateCycleRequestTypeEnum.fertile,
      };

  lucent.UpdateCycleRequestTypeEnum _toUpdateType(CycleEntryType type) =>
      switch (type) {
        CycleEntryType.period => lucent.UpdateCycleRequestTypeEnum.period,
        CycleEntryType.symptoms => lucent.UpdateCycleRequestTypeEnum.symptoms,
        CycleEntryType.intimacy => lucent.UpdateCycleRequestTypeEnum.intimacy,
        CycleEntryType.fertile => lucent.UpdateCycleRequestTypeEnum.fertile,
      };

  lucent.CreateCycleRequestFlowEnum? _toCreateFlow(CycleFlow? flow) =>
      switch (flow) {
        null => null,
        CycleFlow.none => lucent.CreateCycleRequestFlowEnum.none,
        CycleFlow.light => lucent.CreateCycleRequestFlowEnum.light,
        CycleFlow.medium => lucent.CreateCycleRequestFlowEnum.medium,
        CycleFlow.heavy => lucent.CreateCycleRequestFlowEnum.heavy,
      };

  lucent.UpdateCycleRequestFlowEnum? _toUpdateFlow(CycleFlow flow) =>
      switch (flow) {
        CycleFlow.none => lucent.UpdateCycleRequestFlowEnum.none,
        CycleFlow.light => lucent.UpdateCycleRequestFlowEnum.light,
        CycleFlow.medium => lucent.UpdateCycleRequestFlowEnum.medium,
        CycleFlow.heavy => lucent.UpdateCycleRequestFlowEnum.heavy,
      };

  CycleEntryType _fromType(String raw) => switch (raw) {
    'period' => CycleEntryType.period,
    'symptoms' => CycleEntryType.symptoms,
    'intimacy' => CycleEntryType.intimacy,
    'fertile' => CycleEntryType.fertile,
    _ => CycleEntryType.symptoms,
  };

  CycleFlow? _fromFlow(String? raw) => switch (raw) {
    'none' => CycleFlow.none,
    'light' => CycleFlow.light,
    'medium' => CycleFlow.medium,
    'heavy' => CycleFlow.heavy,
    _ => null,
  };

  CycleListData _mapList(lucent.CycleListResponse dto) => CycleListData(
    items: dto.items
        .map(
          (item) => CycleEntry(
            id: item.id,
            date: parseDateTimeOrEpoch(item.date),
            type: _fromType(item.type.value),
            flow: _fromFlow(item.flow),
            symptoms: List<String>.unmodifiable(item.symptoms),
            predicted: item.predicted,
            uncertain: item.uncertain,
            createdAt: parseDateTimeOrEpoch(item.createdAt),
            updatedAt: parseDateTimeOrEpoch(item.updatedAt),
          ),
        )
        .toList(growable: false),
    total: dto.total.toInt(),
  );

  CycleEntry _mapEntry(lucent.CycleResponse dto) => CycleEntry(
    id: dto.id,
    date: parseDateTimeOrEpoch(dto.date),
    type: _fromType(dto.type.value),
    flow: _fromFlow(dto.flow),
    symptoms: List<String>.unmodifiable(dto.symptoms),
    predicted: dto.predicted,
    uncertain: dto.uncertain,
    createdAt: parseDateTimeOrEpoch(dto.createdAt),
    updatedAt: parseDateTimeOrEpoch(dto.updatedAt),
  );
}

/// Generated request extension that keeps explicit nulls (e.g. clearing
/// `flow`) in the PATCH body while still using the generated client method.
class _FullUpdateCycleRequest extends lucent.UpdateCycleRequest {
  _FullUpdateCycleRequest({
    required super.date,
    required super.type,
    super.flow,
    required super.symptoms,
    required super.predicted,
    required super.uncertain,
  });

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date,
    'type': type?.value,
    'flow': flow?.value,
    'symptoms': symptoms,
    'predicted': predicted,
    'uncertain': uncertain,
  };
}
