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
import 'package:luminous/features/record/data/datasources/plans_remote.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/domain/repositories/plan.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Cache-first implementation of [PlanRepository].
///
/// List/item hits return immediately and trigger a throttled background
/// refresh; writes invalidate the whole `plans:` cache prefix. Transient
/// write failures are queued in `pending_sync_queue` for replay.
class LucentPlanRepository implements PlanRepository {
  LucentPlanRepository({
    required this.dataSource,
    required this.cache,
    this.pendingSyncDao,
    this.syncWorker,
  });

  final PlansRemoteDataSource dataSource;
  final HealthExtensionCacheDao cache;
  final PendingSyncDao? pendingSyncDao;
  final SyncWorker? syncWorker;

  DateTime? _lastListRefresh;

  static String _listKey({bool? active, int? limit}) =>
      'plans:list:${active ?? 'all'}:${limit ?? 'default'}';

  static String _itemKey(String id) => 'plans:item:$id';

  @override
  TaskEither<LucentFailure, MealPlanListData> listPlans({
    bool? active,
    int? limit,
  }) {
    return TaskEither.tryCatch(() async {
      final key = _listKey(active: active, limit: limit);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.PlanListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshListInBackground(active: active, limit: limit, key: key);
          return _mapList(dto);
        } catch (e, st) {
          appLog.warning('Plan list cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.listPlans(active: active, limit: limit);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, MealPlan> createPlan(CreateMealPlanInput input) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.createPlan(
          lucent.CreatePlanRequest(
            title: input.title,
            goal: input.goal,
            subtitle: input.subtitle,
            calories: input.calories,
            days: input.days,
            mealsPerDay: input.mealsPerDay,
            proteinG: input.proteinG,
            carbsG: input.carbsG,
            fatG: input.fatG,
            tags: input.tags,
            difficulty: input.difficulty,
            active: input.active,
            day: input.day,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.planCachePrefix);
        return _mapItem(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'create');
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, MealPlan> getPlan(String id) {
    return TaskEither.tryCatch(() async {
      final key = _itemKey(id);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.PlanResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          return _mapItem(dto);
        } catch (e, st) {
          appLog.warning('Plan item cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.getPlan(id);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapItem(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, MealPlan> updatePlan(
    String id,
    UpdateMealPlanInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.updatePlan(
          id,
          _FullUpdatePlanRequest(
            title: input.title,
            goal: input.goal,
            subtitle: input.subtitle,
            calories: input.calories,
            days: input.days,
            mealsPerDay: input.mealsPerDay,
            proteinG: input.proteinG,
            carbsG: input.carbsG,
            fatG: input.fatG,
            tags: input.tags,
            difficulty: input.difficulty,
            active: input.active,
            day: input.day,
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.planCachePrefix);
        return _mapItem(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'update', entityId: id);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deletePlan(String id) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deletePlan(id);
        await cache.removeByPrefix(HealthExtensionSync.planCachePrefix);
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
      entityType: HealthExtensionSync.planEntityType,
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
          final dto = await dataSource.listPlans(active: active, limit: limit);
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Plan list background refresh failed: $e');
        }
      }),
    );
  }

  MealPlanListData _mapList(lucent.PlanListResponse dto) => MealPlanListData(
    items: dto.items
        .map((item) => _mapItem(lucent.PlanResponse.fromJson(item.toJson())))
        .toList(growable: false),
    total: dto.total.toInt(),
  );

  MealPlan _mapItem(lucent.PlanResponse dto) => MealPlan(
    id: dto.id,
    title: dto.title,
    goal: dto.goal,
    subtitle: dto.subtitle,
    calories: dto.calories.toInt(),
    days: dto.days.toInt(),
    mealsPerDay: dto.mealsPerDay.toInt(),
    proteinG: dto.proteinG?.toInt(),
    carbsG: dto.carbsG?.toInt(),
    fatG: dto.fatG?.toInt(),
    tags: List<String>.unmodifiable(dto.tags),
    difficulty: dto.difficulty,
    active: dto.active,
    day: dto.day.toInt(),
    createdAt: parseDateTimeOrEpoch(dto.createdAt),
    updatedAt: parseDateTimeOrEpoch(dto.updatedAt),
  );
}

/// Generated request extension that keeps explicit nulls in the PATCH body so
/// clearing optional fields actually clears them on the server.
class _FullUpdatePlanRequest extends lucent.UpdatePlanRequest {
  _FullUpdatePlanRequest({
    required super.title,
    super.goal,
    super.subtitle,
    required super.calories,
    required super.days,
    required super.mealsPerDay,
    super.proteinG,
    super.carbsG,
    super.fatG,
    super.tags,
    super.difficulty,
    required super.active,
    required super.day,
  });

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'goal': goal,
    'subtitle': subtitle,
    'calories': calories,
    'days': days,
    'mealsPerDay': mealsPerDay,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'tags': tags,
    'difficulty': difficulty,
    'active': active,
    'day': day,
  };
}
