import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show BindingBase;
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/models/pending_sync_error_details.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

import '../connection_providers.dart';

part 'worker.g.dart';

/// Typed capability token for the offline pending-sync worker service.
const PluginServiceToken<SyncWorker> syncWorkerToken =
    PluginServiceToken<SyncWorker>('sync.worker');

/// Replays pending sync items when network connectivity is restored.
///
/// Listens to [Connectivity] stream and triggers [flush] when the device
/// goes from offline to online. Uses the main [Dio] instance to replay
/// queued write operations.
///
/// Each entity type's replay logic is delegated to a registered handler.
/// Handlers are simple async functions that take the raw payload and
/// perform the actual HTTP request.
class SyncWorker {
  SyncWorker({
    required this.pendingSyncDao,
    required this.dio,
    required this.talker,
    Map<String, SyncHandler> handlers = const {},
    Future<List<ConnectivityResult>> Function()? checkConnectivity,
    this.preferences,
  }) : _handlers = Map.from(handlers),
       _checkConnectivity =
           checkConnectivity ?? Connectivity().checkConnectivity;

  final PendingSyncDao pendingSyncDao;
  final Dio dio;
  final talker_pkg.Talker talker;
  final KvStore? preferences;
  final Map<String, SyncHandler> _handlers;
  final Future<List<ConnectivityResult>> Function() _checkConnectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isFlushing = false;

  /// Registers a handler for an entity type.
  void registerHandler(String entityType, SyncHandler handler) {
    _handlers[entityType] = handler;
  }

  /// Starts listening to connectivity changes.
  ///
  /// Connectivity 走平台通道，单元测试与无 UI 的容器里没有 binding 会直接抛
  /// `Binding has not yet been initialized`。监听失败不该让整个 worker（以及
  /// 首个读到它的调用方）崩掉：只是「联网自动重放」这条边没了，手动 flush 与
  /// 登录后 flush 都还在。
  Future<void> start() async {
    try {
      await _subscription?.cancel();
      _subscription = Connectivity().onConnectivityChanged.listen(
        (results) {
          final hasConnection = results.any(
            (r) => r != ConnectivityResult.none,
          );
          if (hasConnection) {
            unawaited(flush());
          }
        },
        // 平台通道在 `listen` 之后才异步抛错（EventChannel 的
        // `receiveBroadcastStream` 在无 binding 时于订阅回调里断言），外层
        // try/catch 抓不到，必须挂 onError。
        onError: (Object error, StackTrace stackTrace) {
          talker.warning(
            'SyncWorker.start: connectivity stream failed, auto-replay '
            'disabled: $error',
          );
        },
        cancelOnError: true,
      );
    } catch (error) {
      talker.warning(
        'SyncWorker.start: connectivity unavailable, auto-replay disabled: '
        '$error',
      );
      _subscription = null;
    }
  }

  /// Stops listening to connectivity changes.
  void stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// Attempts to replay all ready pending items.
  ///
  /// Called automatically on connectivity restore, or can be called
  /// manually (e.g. after a write operation). The returned summary lets a
  /// background worker decide between success and retry.
  Future<SyncFlushResult> flush() async {
    // 没有 Flutter binding 就没有可读的本地库（drift 走平台通道）：直接返回空
    // 结果，而不是让断言从异步链上冒出来把调用方（登录流程）带崩。
    if (BindingBase.debugBindingType() == null) {
      return const SyncFlushResult();
    }
    if (_isFlushing) return const SyncFlushResult();

    // User preference: "sync only on Wi-Fi" skips replay on cellular-only
    // connections. Keep pending items queued for the next Wi-Fi/manual attempt;
    // do not mark them failed.
    if (_isWifiOnlyEnabled() && !await _hasUnmeteredConnection()) {
      talker.info('SyncWorker.flush skipped: Wi-Fi-only sync preference');
      return const SyncFlushResult();
    }

    _isFlushing = true;

    var synced = 0;
    var retryable = 0;
    var permanent = 0;
    var readyCount = 0;
    try {
      final ready = await pendingSyncDao.fetchReady();
      readyCount = ready.length;
      for (final entry in ready) {
        switch (await _replayEntry(entry)) {
          case _ReplayOutcome.synced:
            synced++;
          case _ReplayOutcome.retryable:
            retryable++;
          case _ReplayOutcome.permanent:
            permanent++;
          case _ReplayOutcome.skipped:
            break;
        }
      }
      final pending = readyCount > synced + permanent
          ? readyCount - synced - permanent
          : 0;
      return SyncFlushResult(
        synced: synced,
        retryable: retryable,
        permanent: permanent,
        pending: pending,
      );
    } catch (e) {
      talker.error('SyncWorker.flush: unexpected error: $e');
      final pending = readyCount > synced + permanent
          ? readyCount - synced - permanent
          : 0;
      return SyncFlushResult(
        synced: synced,
        retryable: retryable,
        permanent: permanent,
        pending: pending,
        error: '$e',
      );
    } finally {
      _isFlushing = false;
    }
  }

  bool _isWifiOnlyEnabled() {
    final preferences = this.preferences;
    if (preferences == null) return false;
    return preferences.getOrNull<String>(
          PrefKeys.settingsDataStorageSyncPreference,
        ) ==
        'wifiOnly';
  }

  Future<bool> _hasUnmeteredConnection() async {
    try {
      final results = await _checkConnectivity();
      return results.any(
        (result) =>
            result == ConnectivityResult.wifi ||
            result == ConnectivityResult.ethernet,
      );
    } catch (error) {
      // Platform channel unavailable (tests/headless): do not stall replay
      // indefinitely; the preference can only be enforced when readable.
      talker.debug(
        'SyncWorker._hasUnmeteredConnection failed, allowing flush: $error',
      );
      return true;
    }
  }

  Future<_ReplayOutcome> _replayEntry(PendingSyncEntry entry) async {
    final handler = _handlers[entry.entityType];
    if (handler == null) {
      talker.warning(
        'SyncWorker: no handler for entityType="${entry.entityType}", '
        'skipping item ${entry.id}',
      );
      return _ReplayOutcome.skipped;
    }

    await pendingSyncDao.markSyncing(entry.id);

    try {
      await handler(entry);
      await pendingSyncDao.remove(entry.id);
      talker.info('SyncWorker: synced ${entry.entityType} ${entry.id}');
      return _ReplayOutcome.synced;
    } on DioException catch (e) {
      final failure = LucentErrorMapper.fromObject(e);
      final details = PendingSyncErrorDetails.fromLucentFailure(
        failure,
        e.toString(),
      );
      // A server-declared non-retryable failure (semantic rejection) will
      // reproduce byte-identically on every replay, so park it now instead of
      // spending the remaining attempts. Without an explicit `retryable`,
      // fall back to the attempt budget — the previous behaviour.
      if (details.retryable == false) {
        await _recordFailure(
          entry.id,
          write: () => pendingSyncDao.markPermanentlyFailed(
            entry.id,
            raw: e.toString(),
            details: details,
          ),
          error: e,
        );
        talker.error(
          'SyncWorker: item ${entry.id} rejected as non-retryable '
          '(${failure.code ?? 'no code'}): $e',
        );
        return _ReplayOutcome.permanent;
      }
      final isPermanentlyFailed = entry.retryCount + 1 >= entry.maxRetry;
      await _recordFailure(
        entry.id,
        write: () => pendingSyncDao.markFailed(
          entry.id,
          raw: e.toString(),
          details: details,
        ),
        error: e,
      );
      if (isPermanentlyFailed) {
        talker.error(
          'SyncWorker: item ${entry.id} permanently failed after '
          '${entry.maxRetry} retries: $e',
        );
        return _ReplayOutcome.permanent;
      }
      talker.warning(
        'SyncWorker: item ${entry.id} failed (retry '
        '${entry.retryCount + 1}/${entry.maxRetry}): $e',
      );
      return _ReplayOutcome.retryable;
    } catch (e) {
      final failure = LucentErrorMapper.fromObject(e);
      final isPermanentlyFailed = entry.retryCount + 1 >= entry.maxRetry;
      await _recordFailure(
        entry.id,
        write: () => pendingSyncDao.markFailed(
          entry.id,
          raw: e.toString(),
          details: PendingSyncErrorDetails.fromLucentFailure(
            failure,
            e.toString(),
          ),
        ),
        error: e,
      );
      talker.error('SyncWorker: item ${entry.id} unexpected error: $e');
      return isPermanentlyFailed
          ? _ReplayOutcome.permanent
          : _ReplayOutcome.retryable;
    }
  }

  /// Persists a failed attempt without letting a database write failure escape
  /// the replay loop.
  ///
  /// Every failure branch above has to leave a durable trace: an entry whose
  /// failure state is never written stays "isSyncing = true", so
  /// [PendingSyncDao.fetchReady] filters it out and the item silently
  /// disappears from both the retry queue and the permanently-failed list.
  /// A throwing write (disk full, database closed, constraint change) would
  /// otherwise bubble out of [_replayEntry] and abandon the remaining items.
  ///
  /// [PendingSyncDao.resetForRetry] is the recovery path: it clears
  /// "isSyncing" and the retry counter, so the item is eligible again. When
  /// even that write fails the worker keeps running and the next [flush]
  /// reports the same error rather than dying.
  Future<void> _recordFailure(
    String entryId, {
    required Future<void> Function() write,
    required Object error,
  }) async {
    try {
      await write();
    } catch (writeError, stackTrace) {
      talker.error(
        'SyncWorker: failed to persist the failure state of item $entryId '
        'for $error: $writeError',
        stackTrace,
      );
    }
  }
}

/// Handler function type for replaying a pending sync item.
typedef SyncHandler = Future<void> Function(PendingSyncEntry entry);

enum _ReplayOutcome { synced, retryable, permanent, skipped }

/// Summary of one [SyncWorker.flush] pass.
class SyncFlushResult {
  const SyncFlushResult({
    this.synced = 0,
    this.retryable = 0,
    this.permanent = 0,
    this.pending = 0,
    this.error,
  });

  /// Items removed from the queue.
  final int synced;

  /// Items that failed but still have retry budget.
  final int retryable;

  /// Items parked as permanently failed during this pass.
  final int permanent;

  /// Items still pending after the pass (including skipped/retryable ones).
  final int pending;

  /// Set when the pass aborted before processing the queue.
  final String? error;

  bool get shouldRetry => retryable > 0 || error != null;
}

/// Creates the host sync worker from current app providers.
///
/// [watch] is false when called from a lazy plugin service factory outside a
/// provider build; reads still resolve the same singletons.
SyncWorker createHostSyncWorker(
  Ref ref, {
  KvStore? preferences,
  bool watch = true,
}) {
  final db = watch
      ? ref.watch(appDatabaseProvider)
      : ref.read(appDatabaseProvider);
  final dio =
      (watch
              ? ref.watch(lucentDioClientProvider)
              : ref.read(lucentDioClientProvider))
          .dio;
  final talker = watch ? ref.watch(talkerProvider) : ref.read(talkerProvider);
  final store =
      preferences ??
      (watch
          ? ref.watch(kvStoreServiceProvider)
          : ref.read(kvStoreServiceProvider));
  return SyncWorker(
    pendingSyncDao: db.pendingSyncDao,
    dio: dio,
    talker: talker,
    preferences: store,
  );
}

/// Starts connectivity auto-replay when a Flutter binding is available.
void startSyncWorker(SyncWorker worker) {
  // 平台通道只在有 binding 时可用。单元测试、无 UI 的后台容器里没有 binding，
  // 而 `Connectivity().onConnectivityChanged` 会在订阅回调里直接断言，`try/catch`
  // 与 `onError` 都拦不住（断言抛在 zone 上）。所以先判断 binding 是否就绪：
  // 没有就只提供手动 `flush()`，不订阅网络。
  if (BindingBase.debugBindingType() != null) {
    unawaited(worker.start());
  } else {
    worker.talker.warning(
      'syncWorker: no Flutter binding, connectivity auto-replay disabled',
    );
  }
}

/// Riverpod provider for [SyncWorker].
///
/// The worker is created lazily and starts listening to connectivity
/// changes. Handlers are registered for each entity type that supports
/// offline writes.
@Riverpod(keepAlive: true)
SyncWorker syncWorker(Ref ref) {
  final worker = createHostSyncWorker(ref);
  startSyncWorker(worker);
  ref.onDispose(worker.stop);
  return worker;
}

/// Exposes the count of permanently failed sync items.
///
/// When > 0, the Mine page shows a warning banner so the user knows some
/// offline writes could not be synced. The count is re-evaluated after
/// each [SyncWorker.flush] cycle.
@Riverpod(keepAlive: true)
Future<int> syncFailedCount(Ref ref) async {
  final dao = ref.watch(pendingSyncDaoProvider);
  return dao.permanentlyFailedCount();
}
