import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/session/auth_guarded.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/features/notification/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notification.dart';

part 'notification.g.dart';

const _notificationPageSize = 20;

// ── Notification detail ────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
Future<NotificationDetail?> notificationDetail(Ref ref, String id) async {
  return authGuarded(
    ref: ref,
    fetch: () async {
      // Left 投影到 AsyncValue.error：widget 只消费 provider state。
      final result = await ref
          .watch(notificationRepositoryProvider)
          .findOne(id)
          .run();
      return result.fold((failure) => throw failure, (detail) {
        // Keep the family key authoritative: never render another row's body
        // under this id if a backend payload is inconsistent.
        if (detail == null || detail.id != id) return null;
        return detail;
      });
    },
    signedOutFallback: () => pendingAuthSessionResolution(),
  );
}

// ── Loading-more flag ──────────────────────────────────────────────────────

class _LoadingMoreNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setLoading(bool value) => state = value;
}

final notificationListLoadingMoreProvider =
    NotifierProvider<_LoadingMoreNotifier, bool>(_LoadingMoreNotifier.new);

// ── Notification list controller ────────────────────────────────────────────

class NotificationListController extends AsyncNotifier<NotificationPage> {
  int _currentPage = 1;

  /// Monotonic operation token: only the latest started reload may write state.
  int _operationToken = 0;
  bool _disposed = false;
  bool _disposeRegistered = false;

  /// Coalesces concurrent refresh invalidations into one in-flight reload plus
  /// at most one trailing reload.
  Future<void>? _refreshFuture;
  bool _refreshQueued = false;

  bool get hasMore {
    final value = state.value;
    if (value == null) return false;
    return value.hasMore;
  }

  @override
  Future<NotificationPage> build() async {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() {
        _disposed = true;
        _operationToken++;
      });
    }
    _currentPage = 1;
    _refreshQueued = false;
    return authGuarded(
      ref: ref,
      fetch: _fetchFirstPage,
      signedOutFallback: () => pendingAuthSessionResolution(),
    );
  }

  /// Runs the first page and projects a Left to `AsyncValue.error` by
  /// rethrowing the failure (Riverpod captures it).
  Future<NotificationPage> _fetchFirstPage({bool forceRefresh = false}) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo
        .findAll(
          page: 1,
          pageSize: _notificationPageSize,
          forceRefresh: forceRefresh,
        )
        .run();
    return result.fold((failure) => throw failure, (page) => page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !hasMore || _disposed) return;
    if (_refreshFuture != null) return;
    if (ref.read(notificationListLoadingMoreProvider)) return;

    final op = ++_operationToken;
    ref.read(notificationListLoadingMoreProvider.notifier).setLoading(true);
    try {
      final repo = ref.read(notificationRepositoryProvider);
      final nextPage = _currentPage + 1;
      final result = await repo
          .findAll(page: nextPage, pageSize: _notificationPageSize)
          .run();
      if (_disposed || op != _operationToken) return;
      final page = result.fold((failure) => throw failure, (page) => page);
      _currentPage = nextPage;
      state = AsyncValue.data(
        NotificationPage(
          items: _dedupeById([...current.items, ...page.items]),
          total: page.total,
          page: nextPage,
          pageSize: _notificationPageSize,
        ),
      );
    } catch (e, st) {
      if (!_disposed && op == _operationToken) {
        // Left 与协议异常（FormatException 逃逸 .run()）均投影到错误态。
        state = AsyncValue.error(e, st);
      }
    } finally {
      if (!_disposed) {
        ref
            .read(notificationListLoadingMoreProvider.notifier)
            .setLoading(false);
      }
    }
  }

  Future<void> markAllAsRead() async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.markAllAsRead().run();
    result.fold((failure) => throw failure, (_) {});
    if (!_disposed) ref.invalidate(notificationUnreadCountProvider);
    _currentPage = 1;
    final op = ++_operationToken;
    try {
      final page = await _fetchFirstPage(forceRefresh: true);
      if (!_disposed && op == _operationToken) state = AsyncValue.data(page);
    } catch (e, st) {
      if (!_disposed && op == _operationToken) state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteNotification(String id) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.delete(id).run();
    result.fold((failure) => throw failure, (_) {});
    if (!_disposed) ref.invalidate(notificationUnreadCountProvider);
    _currentPage = 1;
    final op = ++_operationToken;
    try {
      final page = await _fetchFirstPage(forceRefresh: true);
      if (!_disposed && op == _operationToken) state = AsyncValue.data(page);
    } catch (e, st) {
      if (!_disposed && op == _operationToken) state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.markAsRead(id).run();
    result.fold((failure) => throw failure, (_) {});
    if (!_disposed) ref.invalidate(notificationUnreadCountProvider);
    final current = state.value;
    if (current == null || _disposed) return;
    state = AsyncValue.data(
      NotificationPage(
        items: current.items
            .map(
              (item) => item.id == id && !item.isRead
                  ? item.copyWith(isRead: true)
                  : item,
            )
            .toList(),
        total: current.total,
        page: current.page,
        pageSize: current.pageSize,
      ),
    );
  }

  Future<void> markAsUnread(String id) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.markAsUnread(id).run();
    result.fold((failure) => throw failure, (_) {});
    if (!_disposed) ref.invalidate(notificationUnreadCountProvider);
    final current = state.value;
    if (current == null || _disposed) return;
    state = AsyncValue.data(
      NotificationPage(
        items: current.items
            .map(
              (item) => item.id == id && item.isRead
                  ? item.copyWith(isRead: false)
                  : item,
            )
            .toList(),
        total: current.total,
        page: current.page,
        pageSize: current.pageSize,
      ),
    );
  }

  /// Toggles the read status of a notification in-place without refetching.
  Future<void> toggleReadStatus(String id) async {
    final current = state.value;
    if (current == null) return;
    final target = current.items.where((item) => item.id == id).firstOrNull;
    if (target == null) return;
    if (target.isRead) {
      await markAsUnread(id);
    } else {
      await markAsRead(id);
    }
  }

  /// Unified server-data invalidation for arrival / open / resume / pull-to-
  /// refresh: drops the paginated cache and re-reads every loaded page from the
  /// server, keeping the current page depth and de-duplicating by server id.
  /// Repeated calls coalesce and never leak stale responses into state.
  Future<void> refresh() {
    if (_disposed) return Future<void>.value();
    if (_refreshFuture != null) {
      _refreshQueued = true;
      return _refreshFuture!;
    }
    late final Future<void> future;
    future = _drainRefresh().whenComplete(() {
      if (identical(_refreshFuture, future)) _refreshFuture = null;
    });
    _refreshFuture = future;
    return future;
  }

  Future<void> _drainRefresh() async {
    do {
      _refreshQueued = false;
      await _reloadLoadedPagesFromServer();
    } while (_refreshQueued && !_disposed);
  }

  Future<void> _reloadLoadedPagesFromServer() async {
    if (_disposed) return;
    final op = ++_operationToken;
    final repo = ref.read(notificationRepositoryProvider);
    final targetPage = _currentPage < 1 ? 1 : _currentPage;
    final items = <NotificationItem>[];
    var total = 0;
    var lastPage = targetPage;
    try {
      await repo.invalidateCache();
      if (_disposed || op != _operationToken) return;
      if (ref.mounted) ref.invalidate(notificationUnreadCountProvider);
      for (var pageNumber = 1; pageNumber <= targetPage; pageNumber++) {
        final result = await repo
            .findAll(
              page: pageNumber,
              pageSize: _notificationPageSize,
              forceRefresh: true,
            )
            .run();
        if (_disposed || op != _operationToken) return;
        final page = result.fold((failure) => throw failure, (page) => page);
        items.addAll(page.items);
        total = page.total;
        lastPage = pageNumber;
        if (!page.hasMore || page.items.isEmpty) break;
      }
      _currentPage = lastPage;
      state = AsyncValue.data(
        NotificationPage(
          items: _dedupeById(items),
          total: total,
          page: lastPage,
          pageSize: _notificationPageSize,
        ),
      );
    } catch (error, stackTrace) {
      // A failed background refresh keeps the currently rendered page intact.
      if (!_disposed && op == _operationToken && ref.mounted) {
        ref
            .read(talkerProvider)
            .warning('Notification refresh failed: $error', stackTrace);
      }
    }
  }

  List<NotificationItem> _dedupeById(List<NotificationItem> items) {
    final seen = <String>{};
    final result = <NotificationItem>[];
    for (final item in items) {
      if (seen.add(item.id)) result.add(item);
    }
    return result;
  }
}

final notificationListControllerProvider =
    AsyncNotifierProvider<NotificationListController, NotificationPage>(
      NotificationListController.new,
    );

/// One server-data invalidation entry for push arrival / open / resume.
///
/// Clears the paginated DAO cache and refreshes the unread count; if an inbox
/// controller is already mounted it re-reads its loaded pages, otherwise the
/// next build starts from a cache miss without manufacturing a request.
Future<void> invalidateNotificationData(Ref ref) async {
  if (!ref.mounted) return;
  ref.invalidate(notificationUnreadCountProvider);
  if (!ref.exists(notificationListControllerProvider)) {
    await ref.read(notificationRepositoryProvider).invalidateCache();
    return;
  }
  final controller = ref.read(notificationListControllerProvider.notifier);
  await controller.refresh();
}

final notificationInvalidationProvider = Provider<Future<void> Function()>((
  ref,
) {
  return () => invalidateNotificationData(ref);
});
