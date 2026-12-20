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
import 'package:luminous/features/record/data/datasources/meds_remote.dart';
import 'package:luminous/features/record/data/sync/health_extension_sync.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/domain/repositories/meds.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Cache-first implementation of [MedsRepository].
///
/// Transient write failures are queued in `pending_sync_queue` for replay.
class LucentMedsRepository implements MedsRepository {
  LucentMedsRepository({
    required this.dataSource,
    required this.cache,
    this.pendingSyncDao,
    this.syncWorker,
  });

  final MedsRemoteDataSource dataSource;
  final HealthExtensionCacheDao cache;
  final PendingSyncDao? pendingSyncDao;
  final SyncWorker? syncWorker;

  DateTime? _lastStockRefresh;
  DateTime? _lastHistoryRefresh;

  static const _stockKey = 'meds:stock';
  static String _taperKey(String medId) => 'meds:taper:$medId';
  static String _historyKey(DateTime month) =>
      'meds:history:${formatWireMonthKey(month)}';

  @override
  TaskEither<LucentFailure, MedStockListData> listStock() {
    return TaskEither.tryCatch(() async {
      final cached = await cache.fetch(_stockKey);
      if (cached != null) {
        try {
          final dto = lucent.StockListResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshStockInBackground();
          return _mapStockList(dto);
        } catch (e, st) {
          appLog.warning('Stock cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.listStock();
      await cache.replace(_stockKey, jsonEncode(dto.toJson()));
      return _mapStockList(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, MedStockItem> saveStock(
    String medId,
    SaveStockInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final refillAt = input.refillAt;
        final dto = await dataSource.saveStock(
          medId,
          lucent.SaveStockRequest(
            stock: input.stock,
            total: input.total,
            refillAt: refillAt == null ? null : formatWireDateKey(refillAt),
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.medCachePrefix);
        return _mapStockItem(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'save_stock', entityId: medId);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteStock(String medId) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteStock(medId);
        await cache.removeByPrefix(HealthExtensionSync.medCachePrefix);
      } on DioException catch (e) {
        await _enqueueWriteFailure(
          e,
          operation: 'delete_stock',
          entityId: medId,
        );
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, TaperData> getTaper(String medId) {
    return TaskEither.tryCatch(() async {
      final key = _taperKey(medId);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.TaperResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          return _mapTaper(dto);
        } catch (e, st) {
          appLog.warning('Taper cache parse failed, using network', e, st);
        }
      }

      final dto = await dataSource.getTaper(medId);
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapTaper(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, TaperData> saveTaper(
    String medId,
    SaveTaperInput input,
  ) {
    return TaskEither.tryCatch(() async {
      try {
        final dto = await dataSource.saveTaper(
          medId,
          lucent.SaveTaperRequest(
            startDate: formatWireDateKey(input.startDate),
            phases: input.phases
                .map(
                  (p) => lucent.SaveTaperRequestPhases(
                    dose: p.dose,
                    unit: p.unit,
                    days: p.days,
                  ),
                )
                .toList(growable: false),
          ),
        );
        await cache.removeByPrefix(HealthExtensionSync.medCachePrefix);
        return _mapTaper(dto);
      } on DioException catch (e) {
        await _enqueueWriteFailure(e, operation: 'save_taper', entityId: medId);
        rethrow;
      }
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, void> deleteTaper(String medId) {
    return TaskEither.tryCatch(() async {
      try {
        await dataSource.deleteTaper(medId);
        await cache.removeByPrefix(HealthExtensionSync.medCachePrefix);
      } on DioException catch (e) {
        await _enqueueWriteFailure(
          e,
          operation: 'delete_taper',
          entityId: medId,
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
      entityType: HealthExtensionSync.medEntityType,
      operation: operation,
      entityId: entityId,
      error: error,
    );
  }

  @override
  TaskEither<LucentFailure, DoseHistoryData> getDoseHistory(DateTime month) {
    return TaskEither.tryCatch(() async {
      final key = _historyKey(month);
      final cached = await cache.fetch(key);
      if (cached != null) {
        try {
          final dto = lucent.DoseHistoryResponse.fromJson(
            jsonDecode(cached) as Map<String, dynamic>,
          );
          _refreshHistoryInBackground(month: month, key: key);
          return _mapHistory(dto);
        } catch (e, st) {
          appLog.warning(
            'Dose history cache parse failed, using network',
            e,
            st,
          );
        }
      }

      final dto = await dataSource.getDoseHistory(formatWireMonthKey(month));
      await cache.replace(key, jsonEncode(dto.toJson()));
      return _mapHistory(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  void _refreshStockInBackground() {
    final now = DateTime.now();
    final last = _lastStockRefresh;
    if (last != null && now.difference(last) < backgroundRefreshThrottle) {
      return;
    }
    _lastStockRefresh = now;
    unawaited(
      Future(() async {
        try {
          final dto = await dataSource.listStock();
          await cache.replace(_stockKey, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Stock background refresh failed: $e');
        }
      }),
    );
  }

  void _refreshHistoryInBackground({
    required DateTime month,
    required String key,
  }) {
    final now = DateTime.now();
    final last = _lastHistoryRefresh;
    if (last != null && now.difference(last) < backgroundRefreshThrottle) {
      return;
    }
    _lastHistoryRefresh = now;
    unawaited(
      Future(() async {
        try {
          final dto = await dataSource.getDoseHistory(
            formatWireMonthKey(month),
          );
          await cache.replace(key, jsonEncode(dto.toJson()));
        } catch (e) {
          appLog.warning('Dose history background refresh failed: $e');
        }
      }),
    );
  }

  MedStockListData _mapStockList(lucent.StockListResponse dto) =>
      MedStockListData(
        items: dto.items
            .map(
              (item) => MedStockItem(
                medId: item.medId,
                name: item.name,
                strength: item.strength,
                stock: item.stock?.toInt(),
                total: item.total?.toInt(),
                refillAt: parseDateTimeOrNull(item.refillAt),
                updatedAt: parseDateTimeOrNull(item.updatedAt),
              ),
            )
            .toList(growable: false),
      );

  MedStockItem _mapStockItem(lucent.StockItem dto) => MedStockItem(
    medId: dto.medId,
    name: dto.name,
    strength: dto.strength,
    stock: dto.stock?.toInt(),
    total: dto.total?.toInt(),
    refillAt: parseDateTimeOrNull(dto.refillAt),
    updatedAt: parseDateTimeOrNull(dto.updatedAt),
  );

  TaperData _mapTaper(lucent.TaperResponse dto) => TaperData(
    medId: dto.medId,
    startDate: parseDateTimeOrNull(dto.startDate),
    phases: dto.phases
        .map(
          (p) => TaperPhase(
            dose: p.dose.toDouble(),
            unit: p.unit,
            days: p.days?.toInt(),
            startDate: parseDateTimeOrNull(p.startDate),
            endDate: parseDateTimeOrNull(p.endDate),
          ),
        )
        .toList(growable: false),
  );

  DoseHistoryData _mapHistory(lucent.DoseHistoryResponse dto) =>
      DoseHistoryData(
        month: parseDateTimeOrEpoch('${dto.month}-01'),
        days: dto.days
            .map(
              (d) => DoseHistoryDay(
                date: parseDateTimeOrEpoch(d.date),
                taken: d.taken.toInt(),
                skipped: d.skipped.toInt(),
                missed: d.missed.toInt(),
                planned: d.planned.toInt(),
              ),
            )
            .toList(growable: false),
        totals: DoseHistoryTotals(
          taken: dto.totals.taken.toInt(),
          skipped: dto.totals.skipped.toInt(),
          missed: dto.totals.missed.toInt(),
          planned: dto.totals.planned.toInt(),
        ),
        adherence: dto.adherence?.toDouble(),
      );
}
