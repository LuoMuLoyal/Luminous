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
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/record/data/datasources/habit_remote.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/entities/extensions/habit.dart';
import 'package:luminous/features/record/domain/repositories/habit.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Cache-first implementation of [HabitRepository].
class LucentHabitRepository implements HabitRepository {
  LucentHabitRepository({
    required this.dataSource,
    required this.cache,
    this.pendingSyncDao,
    this.syncWorker,
  });

  final HabitRemoteDataSource dataSource;
  final HealthExtensionCacheDao cache;
  final PendingSyncDao? pendingSyncDao;
  final SyncWorker? syncWorker;

  DateTime? _lastListRefresh;

  @override
  TaskEither<LucentFailure, HabitListData> listHabits({
    bool? active,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key = 'habits:list:${active ?? 'all'}:${limit ?? 'default'}';
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.HabitListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshListInBackground(active: active, limit: limit, key: key);
          return _mapList(dto);
        } catch (e, st) {
          appLog.warning('Habit list cache parse failed, using network', e, st);
        }
      }
      final dto = await dataSource.listHabits(active: active, limit: limit);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HabitEntry> createHabit(CreateHabitInput input) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.createHabit(
          lucent.CreateHabitRequest(
            name: input.name,
            targetPerDay: input.targetPerDay,
            active: input.active,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.habitCachePrefix);
        return _mapEntry(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'create');
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HabitEntry> updateHabit(
    String id,
    UpdateHabitInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.updateHabit(
          id,
          lucent.UpdateHabitRequest(
            name: input.name,
            targetPerDay: input.targetPerDay,
            active: input.active,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.habitCachePrefix);
        return _mapEntry(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'update', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteHabit(String id) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteHabit(id);
        await cache.removeByPrefix(HealthExtensionSync.habitCachePrefix);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'delete', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HabitCheckinListData> listHabitCheckins({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key =
          'habits:checkins:${formatWireDateKey(from)}:${formatWireDateKey(to)}:${limit ?? 'default'}';
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.HabitCheckinListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          return _mapCheckinList(dto);
        } catch (e, st) {
          appLog.warning(
            'Habit checkins cache parse failed, using network',
            e,
            st,
          );
        }
      }
      final dto = await dataSource.listHabitCheckins(
        from: from,
        to: to,
        limit: limit,
      );
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapCheckinList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, HabitCheckinEntry> saveHabitCheckin({
    required String habitId,
    required DateTime date,
    required int count,
  }) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.saveHabitCheckin(
          habitId: habitId,
          date: date,
          count: count,
        );
        await cache.removeByPrefix(HealthExtensionSync.habitCachePrefix);
        return _mapCheckin(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'checkin', entityId: habitId);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteHabitCheckin({
    required String habitId,
    required DateTime date,
  }) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteHabitCheckin(habitId: habitId, date: date);
        await cache.removeByPrefix(HealthExtensionSync.habitCachePrefix);
      } on DioException catch (e) {
        await _enqueueWriteFailure(
          e,
          operation: 'checkin_delete',
          entityId: habitId,
        );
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
      entityType: HealthExtensionSync.habitEntityType,
      operation: operation,
      entityId: entityId,
      error: error,
    );
  }

  void _refreshListInBackground({
    required bool? active,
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
          final dto = await dataSource.listHabits(active: active, limit: limit);
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Habit list background refresh failed: $e');
        }
      }),
    );
  }

  HabitListData _mapList(lucent.HabitListResponse dto) => HabitListData(
    items: dto.items.map(_mapListItem).toList(growable: false),
    total: dto.total,
  );

  HabitEntry _mapListItem(lucent.HabitListResponseItems dto) => HabitEntry(
    id: dto.id,
    name: dto.name,
    targetPerDay: dto.targetPerDay,
    active: dto.active,
    createdAt: DateTime.parse(dto.createdAt),
    updatedAt: DateTime.parse(dto.updatedAt),
  );

  HabitEntry _mapEntry(lucent.HabitResponse dto) => HabitEntry(
    id: dto.id,
    name: dto.name,
    targetPerDay: dto.targetPerDay,
    active: dto.active,
    createdAt: DateTime.parse(dto.createdAt),
    updatedAt: DateTime.parse(dto.updatedAt),
  );

  HabitCheckinListData _mapCheckinList(lucent.HabitCheckinListResponse dto) =>
      HabitCheckinListData(
        items: dto.items.map(_mapCheckinItem).toList(growable: false),
        total: dto.total,
      );

  HabitCheckinEntry _mapCheckinItem(lucent.HabitCheckinListResponseItems dto) =>
      HabitCheckinEntry(
        habitId: dto.habitId,
        date: DateTime.parse(dto.date),
        count: dto.count,
      );

  HabitCheckinEntry _mapCheckin(lucent.HabitCheckinResponse dto) =>
      HabitCheckinEntry(
        habitId: dto.habitId,
        date: DateTime.parse(dto.date),
        count: dto.count,
      );
}
