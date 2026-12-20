import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/mine/mine.dart';
import 'package:luminous/app/composition/notification/unread_count.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/daos/mine/mine_dashboard.dart';
import 'package:luminous/core/design/color/semantic_color.dart';
import 'package:luminous/core/design/tokens/icon_size.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/mine/domain/entities/dashboard.dart';
import 'package:luminous/features/mine/domain/repositories/profile.dart';
import 'package:luminous/features/mine/presentation/pages/page.dart';
import 'package:luminous/features/mine/presentation/providers/dashboard.dart';
import 'package:luminous/features/mine/presentation/widgets/views/skeleton_view.dart';
import 'package:luminous/features/settings/presentation/providers/notification/notification.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/composition.dart';
import '../helpers/feature_mocks.dart';
import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  testWidgets('Mine page renders mobile north-star sections', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await _pumpMinePage(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(l10n.tabMine), findsOneWidget);
    expect(find.text(l10n.mineAccountDisplayName), findsOneWidget);
    expect(find.text(l10n.mineCompletionTitle), findsOneWidget);
    expect(find.text(l10n.mineProfileTitle), findsOneWidget);
    expect(find.text(l10n.mineSettingsAccountTitle), findsWidgets);
    expect(find.text(l10n.settingsAssistantBackendTitle), findsOneWidget);
    expect(
      find.text(l10n.mineNotificationReminderSectionTitle),
      findsOneWidget,
    );

    final keys = <String>[
      'mine-account-header',
      'mine-archive-section',
      'mine-ai-privacy-section',
      'mine-notifications-reminder-section',
      'mine-account-security-section',
    ];

    for (final key in keys) {
      final finder = find.byKey(Key(key)).first;
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 200));
      expect(finder, findsOneWidget);
    }

    expect(find.byKey(const Key('mine-campus-surface')), findsNothing);
    expect(find.byKey(const Key('mine-status-overview')), findsNothing);
    expect(find.byKey(const Key('mine-privacy-section')), findsNothing);
    expect(find.byKey(const Key('mine-settings-section')), findsNothing);
    expect(find.text(l10n.mineAccountSettingsTitle), findsNothing);
  });

  testWidgets('Mine page shows notification and reminder summaries', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _SignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_mockSnapshot),
          ),
          notificationUnreadCountProvider.overrideWith((ref) => 3),
          notificationSettingsControllerProvider.overrideWith(
            () => _NotificationSettingsNotifier(
              const NotificationSettingsState(
                medicationReminders: true,
                waterReminders: true,
                isSleepReminderEnabled: true,
                sleepBedtime: TimeOfDay(hour: 23, minute: 0),
                sleepWakeTime: TimeOfDay(hour: 7, minute: 0),
                dndEnabled: true,
                dndStartTime: TimeOfDay(hour: 22, minute: 0),
                dndEndTime: TimeOfDay(hour: 7, minute: 0),
                reminderAdvanceMinutes: 10,
              ),
            ),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text(l10n.mineNotificationReminderSectionTitle),
      findsOneWidget,
    );
    expect(find.text(l10n.mineReminderSectionTitle), findsOneWidget);
    expect(find.text('已开启 3 项 · 提前 10 分钟'), findsOneWidget);
    expect(find.text(l10n.settingsNotificationsDndTitle), findsOneWidget);
    expect(find.text('22:00 - 07:00'), findsOneWidget);
    expect(find.text(l10n.mineNotificationInboxTitle), findsOneWidget);
    expect(
      find.text(l10n.mineNotificationInboxUnreadSummary(3)),
      findsOneWidget,
    );
  });

  testWidgets('Mine notifications section uses a unified icon tone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await _pumpMinePage(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final iconWidgets = tester
        .widgetList<Icon>(
          find.descendant(
            of: find.byKey(const Key('mine-notifications-reminder-section')),
            matching: find.byType(Icon),
          ),
        )
        .where((icon) => icon.size == IconSizeTokens.lg)
        .toList();

    expect(iconWidgets, hasLength(3));
    // Each tile uses a distinct semantic color to convey its category.
    final colors = tester.element(
      find.byKey(const Key('mine-notifications-reminder-section')),
    );
    expect(iconWidgets[0].color, SemanticColor.primary.solid(colors));
    expect(iconWidgets[1].color, SemanticColor.info.solid(colors));
    expect(iconWidgets[2].color, SemanticColor.neutral.solid(colors));
  });

  testWidgets('Mine notifications section routes to settings, dnd, and inbox', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_mockSnapshot),
        ),
        notificationUnreadCountProvider.overrideWith((ref) => 0),
        notificationSettingsControllerProvider.overrideWith(
          () =>
              _NotificationSettingsNotifier(const NotificationSettingsState()),
        ),
      ],
    );
    addTearDown(container.dispose);

    final testRouter = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const MinePage()),
        GoRoute(
          path: '/settings/notifications',
          builder: (context, state) =>
              const Scaffold(body: Text('notification-settings-page')),
        ),
        GoRoute(
          path: '/settings/notifications/dnd',
          builder: (context, state) =>
              const Scaffold(body: Text('notification-dnd-page')),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) =>
              const Scaffold(body: Text('notification-inbox-page')),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(routerConfig: testRouter),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final mobileScroll = find.byType(Scrollable).first;
    final notificationSettingsTile = find.byKey(
      const Key('mine-notification-settings-tile'),
    );
    await tester.scrollUntilVisible(
      notificationSettingsTile,
      200,
      scrollable: mobileScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(notificationSettingsTile.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('notification-settings-page'), findsOneWidget);

    testRouter.pop();
    await tester.pumpAndSettle();
    final dndTile = find.byKey(const Key('mine-dnd-settings-tile'));
    await tester.scrollUntilVisible(dndTile, 120, scrollable: mobileScroll);
    await tester.pumpAndSettle();
    await tester.tap(dndTile.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('notification-dnd-page'), findsOneWidget);

    testRouter.pop();
    await tester.pumpAndSettle();
    final inboxTile = find.byKey(const Key('mine-notification-inbox-tile'));
    await tester.scrollUntilVisible(inboxTile, 120, scrollable: mobileScroll);
    await tester.pumpAndSettle();
    await tester.tap(inboxTile.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('notification-inbox-page'), findsOneWidget);
  });

  testWidgets('Mine page renders signed-out static view without loading', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _SignedOutAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) async => throw Exception('should not fetch when signed out'),
          ),
          mineRepositoryProvider.overrideWithValue(
            const _EmptyPreviewMineRepository(),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(l10n.mineReadinessPreviewTitle), findsOneWidget);
    expect(find.text(l10n.mineAccountGuestDisplayName), findsOneWidget);
    // Login CTAs: hero card + account security tile.
    expect(find.text(l10n.authGoLogin), findsNWidgets(2));
    expect(find.byType(SignInHintBanner), findsNothing);
    expect(find.text(l10n.mineErrorTitle), findsNothing);
    expect(find.byKey(const Key('mine-status-overview')), findsNothing);

    final archiveSection = find.byKey(const Key('mine-archive-section'));
    await tester.ensureVisible(archiveSection);
    await tester.pump();
    expect(archiveSection, findsOneWidget);
    expect(find.text(l10n.mineArchiveEmptyTitle), findsOneWidget);
    expect(find.text(l10n.mineArchiveEmptyDescription), findsOneWidget);
    expect(find.text(l10n.mineProfileMeta('--', '--')), findsNothing);
  });

  testWidgets('Mine loading shows dedicated skeleton placeholder', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final pending = Completer<MineDashboard>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          mineDashboardProvider.overrideWith((ref) => pending.future),
          notificationUnreadCountProvider.overrideWith((ref) => 0),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();

    expect(find.text(l10n.tabMine), findsOneWidget);
    expect(find.byType(MineSkeletonView), findsOneWidget);
    expect(find.byType(InlineSkeletonBlock), findsWidgets);

    expect(find.byKey(const Key('mine-privacy-section')), findsNothing);
    expect(find.byKey(const Key('mine-reminder-section')), findsNothing);
    expect(find.byKey(const Key('mine-settings-section')), findsNothing);
  });

  testWidgets('Mine settings action routes to settings page', (tester) async {
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_mockSnapshot),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (context, state) => const MinePage()),
              GoRoute(
                path: '/settings',
                builder: (context, state) =>
                    const Scaffold(body: Text('settings-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const Key('mine-settings-action')));
    await tester.pumpAndSettle();

    expect(find.text('settings-page'), findsOneWidget);
  });

  testWidgets('Mine account header action routes to profile edit', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_completeSnapshot),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (context, state) => const MinePage()),
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const Scaffold(body: Text('profile-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Lumi'), findsOneWidget);
    expect(find.text(l10n.mineAccountEmailVerified), findsOneWidget);

    // Hero card is no longer entirely tappable — the action button is the
    // sole navigation entry point.
    await tester.tap(find.byKey(const Key('mine-readiness-action')));
    await tester.pumpAndSettle();

    expect(find.text('profile-page'), findsOneWidget);
  });

  testWidgets('Mine avatar edit entry routes to the profile management page', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_completeSnapshot),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (context, state) => const MinePage()),
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const Scaffold(body: Text('profile-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const Key('mine-avatar-edit')));
    await tester.pumpAndSettle();

    // The avatar entry is a navigation entry into Profile's avatar management
    // surface; it must never surface a sheet whose selection is discarded.
    expect(find.text('profile-page'), findsOneWidget);
    expect(find.text('头像设置'), findsNothing);
  });

  testWidgets('Mine avatar edit entry shows login dialog when signed out', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _SignedOutAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) async => throw Exception('should not fetch when signed out'),
          ),
          mineRepositoryProvider.overrideWithValue(
            const _EmptyPreviewMineRepository(),
          ),
        ],
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/mine',
            routes: [
              GoRoute(
                path: '/mine',
                builder: (context, state) => const MinePage(),
              ),
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const Scaffold(body: Text('profile-page')),
              ),
              GoRoute(
                path: '/login',
                builder: (context, state) =>
                    const Scaffold(body: Text('login-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const Key('mine-avatar-edit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth-required-dialog')), findsOneWidget);
    expect(find.text('profile-page'), findsNothing);
  });

  testWidgets('Mine archive routes basic info to edit page', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_mockSnapshot),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (context, state) => const MinePage()),
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const Scaffold(body: Text('profile-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final basicInfo = find.descendant(
      of: find.byKey(const Key('mine-archive-section')),
      matching: find.text(l10n.mineArchiveBasicTitle),
    );
    await tester.ensureVisible(basicInfo);
    await tester.tap(basicInfo);
    await tester.pumpAndSettle();

    expect(find.text('profile-page'), findsOneWidget);
  });

  testWidgets('Mine archive meta shows weight in kg for metric unit system', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_completeSnapshot),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // _completeSnapshot: unitSystem null → metric → weight row shows kg.
    final meta = find.descendant(
      of: find.byKey(const Key('mine-archive-section')),
      matching: find.text('27岁 · 170cm · 60kg'),
    );
    await tester.ensureVisible(meta);
    await tester.pump();
    expect(meta, findsOneWidget);
    expect(find.text('27岁 · 170cm · 60kg'), findsOneWidget);
    expect(find.textContaining('lb'), findsNothing);
  });

  testWidgets('Mine archive meta shows weight in lb for imperial unit system', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_imperialSnapshot),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // _imperialSnapshot: unitSystem imperial → weight row converts to lb
    // (60 kg × 2.2046226218 = 132.28 → round 132), height stays in cm.
    final meta = find.descendant(
      of: find.byKey(const Key('mine-archive-section')),
      matching: find.text('27岁 · 170cm · 132lb'),
    );
    await tester.ensureVisible(meta);
    await tester.pump();
    expect(meta, findsOneWidget);
    expect(find.text('27岁 · 170cm · 132lb'), findsOneWidget);
    expect(find.textContaining('60kg'), findsNothing);
  });

  testWidgets('Mine archive shows login dialog when signed out', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(() => _SignedOutAuthSessionNotifier()),
        healthContextSnapshotProvider.overrideWith(
          (ref) async => throw Exception('should not fetch when signed out'),
        ),
        mineRepositoryProvider.overrideWithValue(const MockMineRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (context, state) => const MinePage()),
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const Scaffold(body: Text('profile-page')),
              ),
              GoRoute(
                path: '/login',
                builder: (context, state) => Scaffold(
                  body: Text(
                    "login-page:${state.uri.queryParameters['return-to']}",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final basicInfo = find.descendant(
      of: find.byKey(const Key('mine-archive-section')),
      matching: find.text(l10n.mineArchiveBasicTitle),
    );
    final basicTile = find.ancestor(
      of: basicInfo,
      matching: find.byType(FTile),
    );
    await tester.scrollUntilVisible(
      basicTile,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(basicTile.hitTestable());
    await tester.pumpAndSettle();

    expect(find.byType(MinePage), findsOneWidget);
    expect(find.text('profile-page'), findsNothing);
    expect(find.byKey(const Key('auth-required-dialog')), findsOneWidget);
    expect(find.text('尚未登录'), findsOneWidget);
    expect(find.text('是否去登录'), findsOneWidget);
    expect(find.text('login-page:/'), findsNothing);

    await tester.tap(find.byKey(const Key('auth-required-cancel-action')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth-required-dialog')), findsNothing);
    expect(find.byType(MinePage), findsOneWidget);
    expect(find.text('profile-page'), findsNothing);

    await tester.ensureVisible(basicInfo);
    await tester.pumpAndSettle();
    await tester.tap(basicTile.hitTestable());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-required-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('auth-required-login-action')));
    await tester.pumpAndSettle();

    expect(find.text('login-page:/'), findsOneWidget);
    expect(find.text('profile-page'), findsNothing);
  });

  test('Mine dashboard uses auth and health-context data', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(
          () => _EmailSignedInAuthSessionNotifier(),
        ),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_mockSnapshot),
        ),
      ],
    );
    addTearDown(container.dispose);

    final dashboard = await container.read(mineDashboardProvider.future);

    expect(dashboard.account.email, 'user@example.com');
    expect(dashboard.account.emailVerified, isTrue);
    expect(dashboard.account.hasPassword, isTrue);
    expect(dashboard.account.linkedIdentityCount, 1);
    expect(dashboard.profile.age, 27);
    expect(dashboard.profile.allergyCount, 2);
    expect(dashboard.profile.currentMedicineCount, 3);
    expect(dashboard.completion.percentLabel, '50%');
    expect(
      dashboard.account.lastLoginAt,
      DateTime.parse('2026-01-02T08:30:00Z'),
    );
    // _mockSnapshot has activeAllergyCount: 2 but no allergy items → no
    // allergy alert card; currentMedicineCount: 3 → medicine card present;
    // the privacy card is always generated.
    expect(
      dashboard.alerts.any(
        (card) => card.titleKey == MineCopyKey.alertAllergyTitle,
      ),
      isFalse,
    );
    expect(
      dashboard.alerts.any(
        (card) => card.titleKey == MineCopyKey.alertMedicineTitle,
      ),
      isTrue,
    );
    expect(
      dashboard.alerts.any(
        (card) => card.titleKey == MineCopyKey.alertPrivacyTitle,
      ),
      isTrue,
    );
  });

  testWidgets('Mine completeness notice shows gaps when profile incomplete', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await _pumpMinePage(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.descendant(
        of: find.byKey(const Key('mine-account-header')),
        matching: find.text(l10n.mineCompletenessGapHeight),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('mine-readiness-gap-sexAtBirth')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('mine-readiness-gap-weight')), findsOneWidget);
  });

  testWidgets(
    'Mine readiness CTA and gap badges open the matching field form',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_mockSnapshot),
          ),
        ],
      );
      addTearDown(container.dispose);
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (context, state) => const MinePage()),
          GoRoute(
            path: '/profile',
            builder: (context, state) => Scaffold(
              body: Text('profile:${state.uri.queryParameters['field']}'),
            ),
          ),
          GoRoute(
            path: '/mine/allergy/new',
            builder: (context, state) =>
                const Scaffold(body: Text('allergy-new')),
          ),
          GoRoute(
            path: '/mine/medicine/new',
            builder: (context, state) =>
                const Scaffold(body: Text('medicine-new')),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestForuiRouterApp(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // CTA lands on the first missing item's actual form (height).
      await tester.tap(find.byKey(const Key('mine-readiness-action')));
      await tester.pumpAndSettle();
      expect(find.text('profile:height'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      // Each gap badge is independently tappable and deep-links to its form.
      await tester.tap(find.byKey(const Key('mine-readiness-gap-sexAtBirth')));
      await tester.pumpAndSettle();
      expect(find.text('profile:sexAtBirth'), findsOneWidget);
    },
  );

  testWidgets('Mine completeness notice hidden when profile complete', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_completeSnapshot),
          ),
          notificationUnreadCountProvider.overrideWith((ref) => 0),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(l10n.mineCompletenessGapTitle), findsNothing);
    expect(find.text(l10n.mineCompletenessGapAction), findsNothing);
    expect(find.text(l10n.mineReadinessManageAction), findsOneWidget);
  });

  testWidgets('Mine completeness notice hidden when signed out', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _SignedOutAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) async => throw Exception('should not fetch when signed out'),
          ),
          mineRepositoryProvider.overrideWithValue(const MockMineRepository()),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(l10n.mineCompletenessGapTitle), findsNothing);
  });

  testWidgets('Mine page does not render campus services section', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_mockSnapshot),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('mine-campus-section')), findsNothing);
    expect(find.byKey(const Key('mine-campus-surface')), findsNothing);
  });
  testWidgets('Mine error state shows StateErrorView with retry', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          mineDashboardProvider.overrideWith(
            (ref) => Future<MineDashboard>.error(Exception('test error')),
          ),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(StateErrorView), findsOneWidget);
    expect(find.text(l10n.mineErrorTitle), findsOneWidget);
    expect(find.text(l10n.mineErrorDescription), findsOneWidget);
    expect(find.text(l10n.todayRetryAction), findsOneWidget);
  });

  testWidgets('Mine page renders real allergy and medicine alert cards', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_alertsSnapshot),
          ),
          notificationUnreadCountProvider.overrideWith((ref) => 0),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final section = find.byKey(const Key('mine-status-alerts-section'));
    expect(section, findsOneWidget);

    // Allergy card: first two active labels + 「等 N 项」suffix, count badge.
    expect(
      find.descendant(of: section, matching: find.text('花粉、青霉素等 3 项')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: section, matching: find.text('3 项')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('mine-status-alert-alertAllergyTitle')),
      findsOneWidget,
    );

    // Medicine card: first two isCurrent display names, count badge.
    expect(
      find.descendant(
        of: section,
        matching: find.text('布洛芬${l10n.commonListSeparator}阿莫西林'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: section, matching: find.text('2 种')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('mine-status-alert-alertMedicineTitle')),
      findsOneWidget,
    );

    // Privacy card always present, with static key-based copy.
    expect(
      find.descendant(
        of: section,
        matching: find.text(l10n.mineAlertPrivacyTitle),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Mine page shows only privacy card when counts are zero', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
          authSessionProvider.overrideWith(
            () => _EmailSignedInAuthSessionNotifier(),
          ),
          healthContextSnapshotProvider.overrideWith(
            (ref) => Future.value(_noAlertsSnapshot),
          ),
          notificationUnreadCountProvider.overrideWith((ref) => 0),
        ],
        child: const TestForuiApp(home: MinePage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final section = find.byKey(const Key('mine-status-alerts-section'));
    expect(section, findsOneWidget);

    // count == 0 → allergy / medicine cards are not generated.
    expect(
      find.descendant(
        of: section,
        matching: find.text(l10n.mineAlertAllergyTitle),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: section,
        matching: find.text(l10n.mineAlertMedicineTitle),
      ),
      findsNothing,
    );
    expect(
      find.byKey(const Key('mine-status-alert-alertAllergyTitle')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('mine-status-alert-alertMedicineTitle')),
      findsNothing,
    );

    // Privacy card always present.
    expect(
      find.descendant(
        of: section,
        matching: find.text(l10n.mineAlertPrivacyTitle),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Mine page desktop layout uses desktop scroll key', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await _pumpMinePage(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Desktop layout uses a PageStorageKey for scroll position
    expect(
      find.byKey(const PageStorageKey<String>('mine-desktop-scroll')),
      findsOneWidget,
    );
    // Core sections still visible on desktop
    expect(find.text(l10n.mineAccountDisplayName), findsOneWidget);
    expect(find.byKey(const Key('mine-status-overview')), findsNothing);
    expect(find.byKey(const Key('mine-ai-privacy-section')), findsOneWidget);
    expect(
      find.byKey(const Key('mine-account-security-section')),
      findsOneWidget,
    );
  });
}

Future<void> _pumpMinePage(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...compositionTestOverrides(),
        mineDashboardDaoProvider.overrideWithValue(_FakeMineDashboardDao()),
        authSessionProvider.overrideWith(() => _SignedInAuthSessionNotifier()),
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_mockSnapshot),
        ),
        notificationUnreadCountProvider.overrideWith((ref) => 0),
      ],
      child: const TestForuiApp(home: MinePage()),
    ),
  );
}

class _EmptyPreviewMineRepository implements MineRepository {
  const _EmptyPreviewMineRepository();

  @override
  TaskEither<LucentFailure, MineDashboard> fetchDashboard() =>
      TaskEither.right(MineDashboard.signedOut());

  @override
  Future<MineDashboard> get signedOutDashboard =>
      Future.value(MineDashboard.signedOut());
}

class _SignedOutAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return const AuthSessionState(isAuthenticated: false, isLoading: false);
  }
}

class _SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return const AuthSessionState(isAuthenticated: true, isLoading: false);
  }
}

class _EmailSignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return AuthSessionState(
      isAuthenticated: true,
      isLoading: false,
      user: AuthUser(
        id: 'user-1',
        email: 'user@example.com',
        nickname: 'Lumi',
        avatar: null,
        emailVerifiedAt: DateTime.parse('2026-01-01T00:00:00Z'),
        hasPassword: true,
        lastLoginAt: DateTime.parse('2026-01-02T08:30:00Z'),
        linkedIdentities: [
          AuthLinkedIdentity(
            id: 'identity-1',
            provider: 'wechat_web',
            email: null,
            emailVerifiedAt: null,
            linkedAt: DateTime.parse('2026-01-02T00:00:00Z'),
          ),
        ],
        createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
        updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
      ),
    );
  }
}

class _NotificationSettingsNotifier extends NotificationSettingsController {
  _NotificationSettingsNotifier(this.fixedState);

  final NotificationSettingsState fixedState;

  @override
  Future<NotificationSettingsState> build() async => fixedState;
}

const _mockSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: 27,
    onboardingCompleted: true,
    activeAllergyCount: 2,
    conditionCount: 1,
    currentMedicineCount: 3,
    missingCoreProfileFields: ['birthDate'],
  ),
  profile: HealthProfile(
    birthDate: '1999-01-15',
    sexAtBirth: null,
    heightCm: null,
    weightKg: null,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: null,
    onboardingCompletedAt: '2026-01-01T00:00:00Z',
    extras: {},
  ),
  allergies: [],
  conditions: [],
  currentMedicines: [],
);

const _completeSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: 27,
    onboardingCompleted: true,
    activeAllergyCount: 2,
    conditionCount: 1,
    currentMedicineCount: 3,
    missingCoreProfileFields: [],
  ),
  profile: HealthProfile(
    birthDate: '1999-01-15',
    sexAtBirth: 'female',
    heightCm: 170.0,
    weightKg: 60.0,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: null,
    onboardingCompletedAt: '2026-01-01T00:00:00Z',
    extras: {},
  ),
  allergies: [],
  conditions: [],
  currentMedicines: [],
);

/// Same profile as [_completeSnapshot] but with imperial unit system, so the
/// archive meta weight row renders in lb (display-only conversion).
const _imperialSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: 27,
    onboardingCompleted: true,
    activeAllergyCount: 2,
    conditionCount: 1,
    currentMedicineCount: 3,
    missingCoreProfileFields: [],
  ),
  profile: HealthProfile(
    birthDate: '1999-01-15',
    sexAtBirth: 'female',
    heightCm: 170.0,
    weightKg: 60.0,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: 'imperial',
    onboardingCompletedAt: '2026-01-01T00:00:00Z',
    extras: {},
  ),
  allergies: [],
  conditions: [],
  currentMedicines: [],
);

/// Snapshot with real active allergy items (3, one beyond the 2-label cap)
/// and real isCurrent medicines (2), driving the「档案提醒」status cards.
const _alertsSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: 27,
    onboardingCompleted: true,
    activeAllergyCount: 3,
    conditionCount: 1,
    currentMedicineCount: 2,
    missingCoreProfileFields: [],
  ),
  profile: HealthProfile(
    birthDate: '1999-01-15',
    sexAtBirth: 'female',
    heightCm: 170.0,
    weightKg: 60.0,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: null,
    onboardingCompletedAt: '2026-01-01T00:00:00Z',
    extras: {},
  ),
  allergies: [
    AllergyItem(
      id: 'allergy-1',
      kind: 'environment',
      label: '花粉',
      reaction: null,
      severity: null,
      isActive: true,
      note: null,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
    AllergyItem(
      id: 'allergy-2',
      kind: 'drug',
      label: '青霉素',
      reaction: null,
      severity: null,
      isActive: true,
      note: null,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
    AllergyItem(
      id: 'allergy-3',
      kind: 'food',
      label: '尘螨',
      reaction: null,
      severity: null,
      isActive: true,
      note: null,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
  ],
  conditions: [],
  currentMedicines: [
    CurrentMedicineItem(
      id: 'medicine-1',
      source: 'manual',
      sourceRefId: null,
      displayName: '布洛芬',
      strengthText: null,
      doseText: null,
      route: null,
      startedAt: null,
      endedAt: null,
      isCurrent: true,
      note: null,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
    CurrentMedicineItem(
      id: 'medicine-2',
      source: 'manual',
      sourceRefId: null,
      displayName: '阿莫西林',
      strengthText: null,
      doseText: null,
      route: null,
      startedAt: null,
      endedAt: null,
      isCurrent: true,
      note: null,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ),
  ],
);

/// Snapshot with zero allergy/medicine counts and no items: only the privacy
/// card should be generated for「档案提醒」.
const _noAlertsSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: 27,
    onboardingCompleted: true,
    activeAllergyCount: 0,
    conditionCount: 1,
    currentMedicineCount: 0,
    missingCoreProfileFields: ['allergies', 'currentMedicines'],
  ),
  profile: HealthProfile(
    birthDate: '1999-01-15',
    sexAtBirth: 'female',
    heightCm: 170.0,
    weightKg: 60.0,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: null,
    onboardingCompletedAt: '2026-01-01T00:00:00Z',
    extras: {},
  ),
  allergies: [],
  conditions: [],
  currentMedicines: [],
);

/// Always a cache miss, so page tests render from the live provider graph.
class _FakeMineDashboardDao implements MineDashboardDao {
  @override
  Future<String?> fetch() async => null;

  @override
  Future<void> replace(String json) async {}

  @override
  Future<void> invalidate() async {}

  @override
  Future<int> cleanup(DateTime cutoff) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
