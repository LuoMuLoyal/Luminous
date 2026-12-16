import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/features/notification/data/repositories/lucent.dart';
import 'package:luminous/features/notification/domain/entities/notification.dart';
import 'package:luminous/features/notification/domain/repositories/notification.dart';
import 'package:luminous/features/notification/presentation/providers/notification.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_helpers.dart';

class _FakeRepo implements NotificationRepository {
  List<NotificationItem> items = <NotificationItem>[];
  int total = 0;
  int invalidateCacheCalls = 0;
  final List<String> findAllLog = <String>[];

  @override
  TaskEither<LucentFailure, NotificationPage> findAll({
    required int page,
    required int pageSize,
    bool forceRefresh = false,
  }) {
    return TaskEither(() async {
      findAllLog.add('$page:$forceRefresh');
      final start = (page - 1) * pageSize;
      final slice = start >= items.length
          ? <NotificationItem>[]
          : items.sublist(
              start,
              (start + pageSize) > items.length
                  ? items.length
                  : start + pageSize,
            );
      return Right(
        NotificationPage(
          items: slice,
          total: total < items.length ? items.length : total,
          page: page,
          pageSize: pageSize,
        ),
      );
    });
  }

  @override
  Future<void> invalidateCache() async {
    invalidateCacheCalls++;
  }

  @override
  TaskEither<LucentFailure, NotificationDetail?> findOne(String id) =>
      TaskEither.right(null);

  @override
  TaskEither<LucentFailure, int> getUnreadCount() =>
      TaskEither.right(items.where((i) => !i.isRead).length);

  @override
  TaskEither<LucentFailure, void> markAllAsRead() => TaskEither.right(null);

  @override
  TaskEither<LucentFailure, void> markAsRead(String id) =>
      TaskEither.right(null);

  @override
  TaskEither<LucentFailure, void> markAsUnread(String id) =>
      TaskEither.right(null);

  @override
  TaskEither<LucentFailure, void> delete(String id) => TaskEither.right(null);
}

NotificationItem _item(String id, {String title = 'T', bool isRead = false}) =>
    NotificationItem(
      id: id,
      type: NotificationType.systemAnnouncement,
      title: title,
      content: 'body $id',
      isRead: isRead,
      createdAt: '2026-12-15T08:00:00.000Z',
    );

void main() {
  setUp(() => KvTestStore.install());

  ProviderContainer makeContainer(_FakeRepo repo) {
    return ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
        notificationRepositoryProvider.overrideWithValue(repo),
      ],
    );
  }

  test(
    'live inbox refresh shows new announcement and keeps loaded pages',
    () async {
      final repo = _FakeRepo();
      repo.items = List.generate(25, (i) => _item('old-$i'));
      repo.total = 25;
      final container = makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(notificationListControllerProvider.future);
      await container
          .read(notificationListControllerProvider.notifier)
          .loadMore();
      expect(
        container.read(notificationListControllerProvider).requireValue.items,
        hasLength(25),
      );
      repo.findAllLog.clear();
      repo.invalidateCacheCalls = 0;

      repo.items = [_item('new-1', title: 'Announcement'), ...repo.items];
      repo.total = 26;
      await container.read(notificationInvalidationProvider)();

      final page = container
          .read(notificationListControllerProvider)
          .requireValue;
      expect(page.items.first.id, 'new-1');
      expect(page.items, hasLength(26));
      expect(page.items.where((i) => i.id == 'new-1'), hasLength(1));
      expect(page.page, 2);
      expect(repo.invalidateCacheCalls, 1);
      expect(repo.findAllLog, containsAll(<String>['1:true', '2:true']));
    },
  );

  test('invalidating an unbuilt inbox only clears cache', () async {
    final repo = _FakeRepo();
    final container = makeContainer(repo);
    addTearDown(container.dispose);

    await container.read(notificationInvalidationProvider)();
    expect(repo.invalidateCacheCalls, 1);
    expect(repo.findAllLog, isEmpty);
  });

  test(
    'same server id is shown once; distinct ids with same title stay separate',
    () async {
      final repo = _FakeRepo();
      repo.items = [_item('a', title: 'Same'), _item('b', title: 'Same')];
      repo.total = 2;
      final container = makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(notificationListControllerProvider.future);
      repo.items = [
        _item('a', title: 'Same'),
        _item('b', title: 'Same'),
        _item('a', title: 'Same'),
      ];
      await container.read(notificationInvalidationProvider)();

      final page = container
          .read(notificationListControllerProvider)
          .requireValue;
      expect(page.items.map((i) => i.id), <String>['a', 'b']);
    },
  );
}
