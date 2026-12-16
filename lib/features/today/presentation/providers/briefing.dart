import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/session/auth_guarded.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/settings/presentation/providers/user_settings.dart';
import 'package:luminous/features/today/domain/entities/briefing.dart';
import 'package:luminous/features/today/presentation/providers/data_access.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Manages the Today AI analysis card using the materialization pattern:
/// cache-first read, backend status mapping, stale/old-card preservation,
/// debounced re-reads on relevant data changes, and bounded read-only follow-up
/// when the server reports a pending analysis with `retryAfterSeconds`.
final todayBriefingAnalysisControllerProvider =
    AsyncNotifierProvider<TodayBriefingNotifier, TodayBriefingCardState>(
      TodayBriefingNotifier.new,
    );

class TodayBriefingNotifier extends AsyncNotifier<TodayBriefingCardState> {
  static const _refreshTopics = {
    DataChangeTopic.dailyRecords,
    DataChangeTopic.doseLogs,
    DataChangeTopic.medicineReminders,
    DataChangeTopic.healthContext,
    DataChangeTopic.currentMedicines,
    DataChangeTopic.userSettings,
    DataChangeTopic.healthEvents,
  };

  static const int _maxScheduledRetryReads = 8;

  Timer? _dataChangeDebounce;
  Timer? _retryTimer;
  AppLifecycleListener? _lifecycleListener;
  TodayBriefingCardState? _lastState;
  TodayBriefing? _lastAnalysis;
  DateTime? _lastTargetDate;
  Future<void>? _resumeFuture;
  bool _resumeQueued = false;
  int _retryReads = 0;
  int _retryGeneration = 0;
  bool _listenersInstalled = false;
  bool _disposed = false;

  @override
  Future<TodayBriefingCardState> build() async {
    _disposed = false;
    _installRefreshListeners();
    _cancelRetryTimer();
    _retryReads = 0;
    _lastAnalysis = null;
    _lastTargetDate = null;

    final session = ref.watch(authSessionProvider);
    if (!session.canAccessProtectedData) {
      return const TodayBriefingCardState.idle();
    }

    final settings = ref.watch(userSettingsControllerProvider).asData?.value;
    if (settings?.digestEnabled == false) {
      return const TodayBriefingCardState.disabled();
    }

    final state = await authGuarded(
      ref: ref,
      fetch: () => _fetch(clock.now()),
      signedOutFallback: () async => const TodayBriefingCardState.idle(),
    );
    if (!_disposed) {
      _lastState = state;
      _scheduleRetryIfNeeded();
    }
    return state;
  }

  void _installRefreshListeners() {
    if (_listenersInstalled) return;
    _listenersInstalled = true;

    ref.listen(dataChangeBusProvider, (previous, next) {
      if (!_hasRelevantDataChange(previous, next)) return;
      _scheduleDataRefresh();
    });

    ref.onCancel(() {
      // No listeners: stop background read cadence until needed again.
      _cancelRetryTimer();
    });
    ref.onResume(() {
      unawaited(
        Future<void>.microtask(() {
          if (!_disposed) _scheduleRetryIfNeeded();
        }),
      );
    });

    _lifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          unawaited(
            Future<void>.microtask(() {
              if (!_disposed) unawaited(_refreshOnResume());
            }),
          );
        } else if (state == AppLifecycleState.paused) {
          _cancelRetryTimer();
        }
      },
    );

    ref.onDispose(() {
      _disposed = true;
      _dataChangeDebounce?.cancel();
      _cancelRetryTimer();
      _lifecycleListener?.dispose();
    });
  }

  bool _hasRelevantDataChange(
    Map<String, int>? previous,
    Map<String, int> next,
  ) {
    return _refreshTopics.any((topic) => previous?[topic] != next[topic]);
  }

  void _scheduleDataRefresh() {
    if (!_isAuthenticated) return;
    _dataChangeDebounce?.cancel();
    _dataChangeDebounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(_refreshSilently());
    });
  }

  bool get _isAuthenticated => ref.read(authSessionProvider).isAuthenticated;

  /// Reads the persisted analysis for [targetDate] only. Never calls refresh or
  /// generate; a 403 disables the card, any other failure is rethrown.
  Future<TodayBriefingCardState> _fetch(DateTime targetDate) async {
    final repo = ref.read(todayBriefingRepositoryProvider);
    final result = await repo.read(targetDate).run();
    return result.fold(
      (failure) {
        if (failure.statusCode == 403) {
          return const TodayBriefingCardState.disabled();
        }
        throw failure;
      },
      (analysis) {
        _lastTargetDate = targetDate;
        _lastAnalysis = analysis;
        final state = _mapToCardState(analysis, previous: _lastState?.analysis);
        _lastState = state;
        return state;
      },
    );
  }

  Future<TodayBriefing> _readOnlyAnalysis(DateTime targetDate) async {
    final repo = ref.read(todayBriefingRepositoryProvider);
    final result = await repo.read(targetDate).run();
    return result.fold((failure) => throw failure, (analysis) => analysis);
  }

  TodayBriefingCardState _mapToCardState(
    TodayBriefing analysis, {
    TodayBriefing? previous,
  }) {
    final status = analysis.materializationStatus;
    if (status == TodayBriefingMaterializationStatus.empty) {
      return TodayBriefingCardState.success(
        null,
        materializationStatus: status,
        computedAt: analysis.generatedAt,
        sourceVersion: analysis.sourceVersion,
        computedVersion: analysis.computedVersion,
      );
    }

    final shouldPreservePrevious =
        status == TodayBriefingMaterializationStatus.pending ||
        status == TodayBriefingMaterializationStatus.stale ||
        status == TodayBriefingMaterializationStatus.failed;
    final effectiveAnalysis =
        (shouldPreservePrevious && analysis.summary.isEmpty && previous != null)
        ? previous
        : analysis;

    return TodayBriefingCardState.success(
      effectiveAnalysis,
      materializationStatus: status,
      computedAt: analysis.generatedAt,
      sourceVersion: analysis.sourceVersion,
      computedVersion: analysis.computedVersion,
    );
  }

  bool _sameCard(
    TodayBriefingCardState? previous,
    TodayBriefingCardState next,
  ) {
    if (previous == null) return false;
    return previous.status == next.status &&
        previous.materializationStatus == next.materializationStatus &&
        previous.sourceVersion == next.sourceVersion &&
        previous.computedVersion == next.computedVersion &&
        previous.computedAt == next.computedAt &&
        previous.analysis?.date == next.analysis?.date &&
        previous.analysis?.summary == next.analysis?.summary &&
        previous.analysis?.bullets.length == next.analysis?.bullets.length &&
        previous.analysis?.briefingGenerated ==
            next.analysis?.briefingGenerated;
  }

  Future<void> _refreshSilently() async {
    if (_disposed || !_isAuthenticated) return;
    _cancelRetryTimer();
    try {
      final state = await _fetch(clock.now());
      if (!_disposed && _isAuthenticated) {
        _lastState = state;
        this.state = AsyncData(state);
        _scheduleRetryIfNeeded();
      }
    } catch (error, stackTrace) {
      ref
          .read(talkerProvider)
          .warning('Today AI data change refresh failed: $error', stackTrace);
    }
  }

  Future<void> _refreshOnResume() {
    if (_disposed || !_isAuthenticated) return Future<void>.value();
    if (_resumeFuture != null) {
      _resumeQueued = true;
      return _resumeFuture!;
    }
    late final Future<void> future;
    future = _drainResumeRefresh().whenComplete(() {
      if (identical(_resumeFuture, future)) _resumeFuture = null;
    });
    _resumeFuture = future;
    return future;
  }

  Future<void> _drainResumeRefresh() async {
    do {
      _resumeQueued = false;
      await _refreshOnResumeOnce();
    } while (_resumeQueued && !_disposed);
  }

  Future<void> _refreshOnResumeOnce() async {
    if (_disposed || !_isAuthenticated) return;
    _cancelRetryTimer();
    final previous = _lastState;
    try {
      final state = await _fetch(clock.now());
      if (_disposed || !_isAuthenticated) return;
      _lastState = state;
      if (!_sameCard(previous, state)) {
        this.state = AsyncData(state);
      }
      _scheduleRetryIfNeeded();
    } catch (error, stackTrace) {
      ref
          .read(talkerProvider)
          .warning('Today AI resume refresh failed: $error', stackTrace);
    }
  }

  /// Manual refresh. The previous card is kept visible during the request.
  Future<void> refresh() async {
    if (!_isAuthenticated) return;
    _cancelRetryTimer();

    final settings = ref.read(userSettingsControllerProvider).asData?.value;
    if (settings?.digestEnabled == false) {
      if (!_disposed) {
        state = const AsyncData(TodayBriefingCardState.disabled());
      }
      return;
    }

    final repo = ref.read(todayBriefingRepositoryProvider);
    final previousAnalysis = state.asData?.value.analysis;
    final targetDate = clock.now();
    final Either<LucentFailure, TodayBriefing> result;
    try {
      result = await repo.refresh(targetDate).run();
    } on FormatException catch (e, st) {
      // 协议不变量（非 problem+json / 畸形 body）：直接投影为错误态，不抛出。
      ref.read(talkerProvider).error('TodayBriefingNotifier.refresh: $e');
      if (!_disposed) {
        state = AsyncError(LucentErrorMapper.fromObject(e), st);
      }
      return;
    }
    result.fold(
      (failure) {
        ref
            .read(talkerProvider)
            .error('TodayBriefingNotifier.refresh: $failure');
        if (failure.statusCode == 403) {
          if (!_disposed) {
            state = const AsyncData(TodayBriefingCardState.disabled());
          }
          return;
        }
        if (!_disposed) {
          state = AsyncError(failure, StackTrace.current);
        }
      },
      (analysis) {
        if (!_disposed) {
          final nextState = _mapToCardState(
            analysis,
            previous: previousAnalysis,
          );
          _lastState = nextState;
          _lastAnalysis = analysis;
          _lastTargetDate = targetDate;
          _retryReads = 0;
          state = AsyncData(nextState);
          _scheduleRetryIfNeeded();
        }
      },
    );
  }

  void _cancelRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryGeneration++;
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  bool _sameLocalDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _scheduleRetryIfNeeded() {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (_disposed || !_isAuthenticated) return;
    final state = _lastState;
    final analysis = _lastAnalysis;
    final targetDate = _lastTargetDate;
    if (state == null || analysis == null || targetDate == null) return;
    if (state.materializationStatus !=
        TodayBriefingMaterializationStatus.pending) {
      _retryReads = 0;
      return;
    }
    if (_retryReads >= _maxScheduledRetryReads) return;
    final seconds = analysis.retryAfterSeconds;
    if (seconds == null || seconds <= 0) return;
    if (!_sameLocalDate(clock.now(), targetDate)) return;

    final generation = ++_retryGeneration;
    _retryTimer = Timer(Duration(seconds: seconds), () {
      _retryTimer = null;
      unawaited(_followUpRead(targetDate, generation));
    });
  }

  Future<void> _followUpRead(DateTime targetDate, int generation) async {
    if (_disposed || !_isAuthenticated) return;
    if (generation != _retryGeneration) return;
    if (_lastState?.materializationStatus !=
        TodayBriefingMaterializationStatus.pending) {
      return;
    }
    if (_retryReads >= _maxScheduledRetryReads) return;
    final now = clock.now();
    if (!_sameLocalDate(now, targetDate)) return;
    final targetKey = _dateKey(targetDate);
    _retryReads++;

    final previous = _lastState;
    try {
      final analysis = await _readOnlyAnalysis(targetDate);
      if (_disposed || !_isAuthenticated || generation != _retryGeneration) {
        return;
      }
      // The card belongs to the target date; never write yesterday's pending
      // result into today's card after midnight.
      if (!_sameLocalDate(clock.now(), targetDate)) return;
      if (analysis.date != targetKey) return;

      final nextState = _mapToCardState(analysis, previous: previous?.analysis);
      _lastState = nextState;
      _lastAnalysis = analysis;
      _lastTargetDate = targetDate;
      if (!_sameCard(previous, nextState)) {
        state = AsyncData(nextState);
      }
      _scheduleRetryIfNeeded();
    } catch (error, stackTrace) {
      if (_disposed || generation != _retryGeneration) return;
      ref
          .read(talkerProvider)
          .warning('Today AI follow-up read failed: $error', stackTrace);
      // Keep the previous card visible and retry only within the bounded cap.
      _scheduleRetryIfNeeded();
    }
  }

  void reset() {
    _cancelRetryTimer();
    if (!_disposed) state = const AsyncData(TodayBriefingCardState.idle());
  }
}
