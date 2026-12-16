import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/notification/domain/entities/notification.dart';
import 'package:luminous/features/notification/presentation/pages/detail.dart';
import 'package:luminous/features/notification/presentation/providers/notification.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

Widget _testApp(Widget child) {
  return TestForuiApp(home: child);
}

void main() {
  testWidgets(
    'NotificationDetailPage shows not found for missing notification',
    (tester) async {
      KvTestStore.install(seed: const <String, Object>{});
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

      final container = ProviderContainer(
        overrides: [
          notificationDetailProvider(
            'missing-id',
          ).overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationDetailProvider('missing-id').future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _testApp(
            const NotificationDetailPage(notificationId: 'missing-id'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(l10n.notificationNotFoundTitle), findsOneWidget);
      expect(find.text(l10n.notificationNotFoundDescription), findsOneWidget);
    },
  );

  testWidgets('NotificationDetailPage shows notification content', (
    tester,
  ) async {
    KvTestStore.install(seed: const <String, Object>{});
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    final container = ProviderContainer(
      overrides: [
        notificationDetailProvider('n1').overrideWith(
          (ref) async => const NotificationDetail(
            id: 'n1',
            type: NotificationType.systemAnnouncement,
            title: 'System Update',
            content: 'The system will be updated tonight at 2am.',
            isRead: false,
            createdAt: '2026-06-10T08:00:00.000Z',
            readAt: null,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notificationDetailProvider('n1').future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _testApp(const NotificationDetailPage(notificationId: 'n1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('System Update'), findsOneWidget);
    expect(
      find.text('The system will be updated tonight at 2am.'),
      findsOneWidget,
    );
    // Action buttons
    expect(find.text(l10n.notificationActionMarkRead), findsOneWidget);
    expect(find.text(l10n.notificationActionDelete), findsOneWidget);
  });

  testWidgets(
    'unknown notification action does not show a dead action button',
    (tester) async {
      KvTestStore.install(seed: const <String, Object>{});
      final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

      final container = ProviderContainer(
        overrides: [
          notificationDetailProvider('n2').overrideWith(
            (ref) async => const NotificationDetail(
              id: 'n2',
              type: NotificationType.systemAnnouncement,
              title: 'Notice',
              content: 'Body',
              isRead: true,
              createdAt: '2026-06-10T08:00:00.000Z',
              action: 'https://example.com',
              readAt: null,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(notificationDetailProvider('n2').future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _testApp(const NotificationDetailPage(notificationId: 'n2')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notice'), findsOneWidget);
      expect(find.text(l10n.notificationActionNavigate), findsNothing);
    },
  );

  testWidgets('valid announcement target shows action button', (tester) async {
    KvTestStore.install(seed: const <String, Object>{});
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    final container = ProviderContainer(
      overrides: [
        notificationDetailProvider('n3').overrideWith(
          (ref) async => const NotificationDetail(
            id: 'n3',
            type: NotificationType.systemAnnouncement,
            title: 'Notice',
            content: 'Body',
            isRead: true,
            createdAt: '2026-06-10T08:00:00.000Z',
            action: '/settings/notifications',
            readAt: null,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(notificationDetailProvider('n3').future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _testApp(const NotificationDetailPage(notificationId: 'n3')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.notificationActionNavigate), findsOneWidget);
  });
}
