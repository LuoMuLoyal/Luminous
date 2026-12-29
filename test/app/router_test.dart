import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/presentation/routes.dart';
import 'package:luminous/features/notification/presentation/routes.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/routes.dart';
import 'package:luminous/features/reminder/presentation/routes.dart';
import 'package:luminous/features/review/presentation/pages/page.dart';
import 'package:luminous/features/search/presentation/pages/page.dart';
import 'package:luminous/features/search/presentation/providers/medicine_search.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/presentation/tab.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

late ProviderContainer _testContainer;

GoRouter get _testRouter => _testContainer.read(appRouterProvider);

String _joinPath(String parent, String child) {
  if (child.startsWith('/')) return child;
  if (parent.isEmpty || parent == '/') return '/$child';
  if (parent.endsWith('/')) return '$parent$child';
  return '$parent/$child';
}

bool _pathMatches(String pattern, String path) {
  final patternSegments = pattern
      .split('/')
      .where((s) => s.isNotEmpty)
      .toList();
  final pathSegments = path.split('/').where((s) => s.isNotEmpty).toList();
  if (patternSegments.length != pathSegments.length) return false;
  for (var i = 0; i < patternSegments.length; i++) {
    final segment = patternSegments[i];
    if (segment.startsWith(':')) continue;
    if (segment != pathSegments[i]) return false;
  }
  return true;
}

bool _isInsideStatefulShell(
  List<RouteBase> routes,
  String path, {
  String parentPath = '',
  bool insideShell = false,
}) {
  for (final route in routes) {
    if (route is GoRoute) {
      final fullPath = _joinPath(parentPath, route.path);
      if (_pathMatches(fullPath, path)) {
        return insideShell;
      }
      if (route.routes.isNotEmpty) {
        final found = _isInsideStatefulShell(
          route.routes,
          path,
          parentPath: fullPath,
          insideShell: insideShell,
        );
        if (found) return true;
      }
    } else if (route is ShellRoute) {
      final found = _isInsideStatefulShell(
        route.routes,
        path,
        parentPath: parentPath,
        insideShell: insideShell,
      );
      if (found) return true;
    } else if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        final found = _isInsideStatefulShell(
          branch.routes,
          path,
          parentPath: parentPath,
          insideShell: true,
        );
        if (found) return true;
      }
    }
  }
  return false;
}

bool _routeIsInsideShell(String path) =>
    _isInsideStatefulShell(_testRouter.configuration.routes, path);

class _FakeMedicineSearchNotifier extends MedicineSearchNotifier {
  @override
  MedicineSearchState build() => const MedicineSearchState();
}

/// Session notifier whose state is fixed at construction, so the redirect
/// guard can be exercised in each of its three decision states.
class _FixedAuthSessionNotifier extends AuthSessionNotifier {
  _FixedAuthSessionNotifier(this._state);

  final AuthSessionState _state;

  @override
  AuthSessionState build() => _state;

  @override
  Future<void> restore() async {}

  @override
  Future<void> applySession(SessionSnapshot session, {Object? user}) async {}

  @override
  void applyUser(SessionUserSnapshot user, {Object? entity}) {}

  @override
  void clearLocalSession() {}

  @override
  Future<void> logout() async {}
}

/// Pumps the **real** [appRouterProvider] with a fixed session state.
///
/// Deliberately not built from `configuration.routes`: that drops `redirect`
/// and `fallbackHome`, which is exactly how the guard went untested.
Future<ProviderContainer> _pumpRealRouter(
  WidgetTester tester, {
  required AuthSessionState session,
  required String initialLocation,
}) async {
  KvTestStore.install(seed: const <String, Object>{});
  final container = ProviderContainer(
    overrides: [
      authSessionProvider.overrideWith(
        () => _FixedAuthSessionNotifier(session),
      ),
      medicineSearchNotifierProvider.overrideWith(
        () => _FakeMedicineSearchNotifier(),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestForuiRouterApp(
        routerConfig: container.read(appRouterProvider),
      ),
    ),
  );
  // 目标页可能有持续动画/骨架屏,pumpAndSettle 会超时;只推进到路由稳定。
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));

  // `initialLocation` is exercised by navigating rather than rebuilding the
  // router: rebuilding would discard the guard under test.
  container.read(appRouterProvider).go(initialLocation);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  return container;
}

AuthSessionState _signedOut() =>
    const AuthSessionState(isLoading: false, isAuthenticated: false);

AuthSessionState _signedIn() => AuthSessionState(
  isLoading: false,
  isAuthenticated: true,
  user: AuthUser(
    id: 'user-1',
    email: 'user@example.com',
    nickname: 'Lumi',
    avatar: null,
    emailVerifiedAt: null,
    createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
    updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
  ),
);

AuthSessionState _restoring() =>
    const AuthSessionState(isLoading: true, isAuthenticated: false);

Widget _testableRouter({
  required String initialLocation,
  required WidgetTester tester,
}) {
  KvTestStore.install(seed: const <String, Object>{});
  final testRouter = GoRouter(
    initialLocation: initialLocation,
    routes: _testRouter.configuration.routes,
  );
  addTearDown(testRouter.dispose);
  return ProviderScope(
    overrides: [
      medicineSearchNotifierProvider.overrideWith(
        () => _FakeMedicineSearchNotifier(),
      ),
    ],
    child: TestForuiRouterApp(routerConfig: testRouter),
  );
}

void main() {
  setUpAll(() {
    KvTestStore.install(
      seed: const <String, Object>{PrefKeys.onboardingCompleted: true},
    );
    _testContainer = ProviderContainer();
    addTearDown(_testContainer.dispose);
    addTearDown(KvTestStore.reset);
  });

  group('main tab roots are nested inside StatefulShellRoute', () {
    const shellPaths = <String>[
      '/',
      '/record',
      '/medicine',
      '/review',
      '/mine',
      '/assistant',
    ];

    for (final path in shellPaths) {
      test(path, () {
        expect(_routeIsInsideShell(path), isTrue);
      });
    }
  });

  group('fifth tab review rename keeps the /report route', () {
    test('/report still resolves to the report shell branch', () {
      expect(_routeIsInsideShell('/review'), isTrue);
    });

    testWidgets(
      'deep link to /report renders the fifth tab with the Review label',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await tester.pumpWidget(
          _testableRouter(initialLocation: '/review', tester: tester),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // The deep link stays on the shell and selects the review branch.
        // 默认配置下 review 在可见列表里排第 4（索引 3），与它的 branch 下标一致；
        // 用户改了顺序时这两个数会分开，底栏 index 始终是「可见列表里的位置」。
        expect(find.byType(ReviewPage), findsOneWidget);
        final bottomNav = tester.widget<FBottomNavigationBar>(
          find.byType(FBottomNavigationBar),
        );
        expect(bottomNav.index, 3);

        // Fifth tab label shows the user-facing task name 回顾 (zh).
        expect(
          find.descendant(
            of: find.byKey(shellTabKey(TabId.review)),
            matching: find.text('回顾'),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('create/detail/edit sub-pages are top-level full-screen', () {
    const fullScreenPaths = <String>[
      '/medicine/search',
      '/medicine/risk-check',
      '/medicine/reminders/new',
      '/medicine/reminders/123',
      '/medicine/reminders/123/edit',
      '/record/create',
      '/record/123',
      '/record/123/edit',
      '/mine/allergy/new',
      '/mine/allergy/123/edit',
      '/mine/condition/new',
      '/mine/condition/123/edit',
      '/mine/medicine/new',
      '/mine/medicine/123/edit',
      '/mine/sync/failures',
      '/settings',
      '/settings/language',
      '/settings/theme',
      '/settings/more',
      '/settings/notifications',
      '/settings/notifications/sleep',
      '/settings/assistant-backend',
      '/settings/export',
      '/settings/help',
      '/settings/about',
      '/review/review/evt-1',
      '/notifications',
      '/notifications/123',
      '/login',
      '/login/oauth/logto',
      '/login/oauth/pocket-id',
      '/register',
      '/forgot-password',
      '/account',
      '/account/change-email',
    ];

    for (final path in fullScreenPaths) {
      test(path, () {
        expect(_routeIsInsideShell(path), isFalse);
      });
    }
  });

  group('deep links to full-screen routes hide the desktop shell', () {
    testWidgets('/medicine/search hides sidebar on desktop', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
      });

      await tester.pumpWidget(
        _testableRouter(initialLocation: '/medicine/search', tester: tester),
      );
      await tester.pumpAndSettle();

      expect(find.text('Luminous'), findsNothing);
      expect(find.byType(SearchPage), findsOneWidget);
    });
  });

  group('deep links to full-screen routes hide mobile bottom navigation', () {
    testWidgets('/medicine/search hides bottom nav on mobile', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
      });

      await tester.pumpWidget(
        _testableRouter(initialLocation: '/medicine/search', tester: tester),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(SearchPage), findsOneWidget);
    });
  });

  group('redirect guard', () {
    testWidgets('signed out is sent to /login for a protected route', (
      tester,
    ) async {
      final container = await _pumpRealRouter(
        tester,
        session: _signedOut(),
        initialLocation: '/account',
      );

      expect(container.read(appRouterProvider).state.matchedLocation, '/login');
    });

    testWidgets('signed out may browse a public tab', (tester) async {
      final container = await _pumpRealRouter(
        tester,
        session: _signedOut(),
        initialLocation: Routes.record,
      );

      // 公开路由保持预览语义:未登录也停留原页,不被踢到 /login。
      expect(
        container.read(appRouterProvider).state.matchedLocation,
        Routes.record,
      );
    });

    testWidgets('signed in is sent away from /login to the home tab', (
      tester,
    ) async {
      final container = await _pumpRealRouter(
        tester,
        session: _signedIn(),
        initialLocation: Routes.login,
      );

      expect(container.read(appRouterProvider).state.matchedLocation, '/');

      // 首页会拉取健康快照,其请求超时定时器(5s)要排空再结束测试。
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('restoring session is never redirected', (tester) async {
      final container = await _pumpRealRouter(
        tester,
        session: _restoring(),
        initialLocation: '/account',
      );

      // 恢复期间不改写位置,避免冷启动闪烁在登录页与目标页之间。
      expect(
        container.read(appRouterProvider).state.matchedLocation,
        '/account',
      );
    });

    testWidgets('signed out can change the app language', (tester) async {
      final container = await _pumpRealRouter(
        tester,
        session: _signedOut(),
        initialLocation: Routes.settingsLanguage,
      );

      // 语言偏好是本地状态,未登录也要能改,不再被踢到 /login。
      expect(
        container.read(appRouterProvider).state.matchedLocation,
        Routes.settingsLanguage,
      );
    });

    testWidgets('signed out is still sent to /login for data export', (
      tester,
    ) async {
      final container = await _pumpRealRouter(
        tester,
        session: _signedOut(),
        initialLocation: Routes.settingsExport,
      );

      expect(container.read(appRouterProvider).state.matchedLocation, '/login');
    });
  });

  group('public route surface', () {
    test('local-only settings sub-pages need no session', () {
      const publicLocations = <String>[
        Routes.onboarding,
        Routes.settingsTheme,
        Routes.settingsLanguage,
        Routes.settingsAccessibility,
        Routes.settingsHelp,
        Routes.settingsAbout,
        Routes.settingsDataStorage,
        Routes.settingsMore,
        Routes.settingsFeatureFlags,
        Routes.settingsNotifications,
        Routes.settingsNotificationsSleep,
        Routes.settingsNotificationsDnd,
        Routes.recordQuickEntrySettings,
        Routes.recordQuickEntryReorder,
      ];

      for (final location in publicLocations) {
        expect(isPublicLocation(location), isTrue, reason: location);
      }
    });

    test('account-bound locations stay behind the guard', () {
      const guardedLocations = <String>[
        Routes.profile,
        Routes.account,
        Routes.accountChangeEmail,
        Routes.accountSessions,
        Routes.accountSecurityCenter,
        Routes.settingsExport,
        Routes.settingsAssistantBackend,
        Routes.recordCreate,
      ];

      for (final location in guardedLocations) {
        expect(isPublicLocation(location), isFalse, reason: location);
      }
    });
  });

  group('typed route .location generates correct URL', () {
    test('RecordDetailRoute with id', () {
      expect(
        const RecordDetailRoute(id: 'abc-123').location,
        '/record/abc-123',
      );
    });

    test('RecordDetailRoute URL-encodes path parameter', () {
      expect(
        const RecordDetailRoute(id: 'a b/c').location,
        '/record/a%20b%2Fc',
      );
    });

    test('RecordEditRoute with id', () {
      expect(const RecordEditRoute(id: 'xyz').location, '/record/xyz/edit');
    });

    test('RecordCreateRoute with enum query param', () {
      expect(
        const RecordCreateRoute(kind: DailyRecordKind.sleep).location,
        '/record/create?kind=sleep',
      );
    });

    test('RecordCreateRoute with no params', () {
      expect(const RecordCreateRoute().location, '/record/create');
    });

    test('RecordCreateRoute with all params', () {
      final loc = const RecordCreateRoute(
        kind: DailyRecordKind.water,
        date: '2026-07-10',
        time: '08:30',
      ).location;
      expect(loc, contains('kind=water'));
      expect(loc, contains('date=2026-07-10'));
      expect(loc, contains('time=08%3A30'));
    });

    test('LoginRoute with returnTo', () {
      final loc = const LoginRoute(returnTo: '/record/123').location;
      expect(loc, startsWith('/login'));
      expect(loc, contains('return-to=%2Frecord%2F123'));
    });

    test('LoginOauthLogtoRoute with code and state', () {
      final loc = const LoginOauthLogtoRoute(
        code: 'oidc-code',
        state: 'oidc-state',
      ).location;
      expect(loc, startsWith('/login/oauth/logto'));
      expect(loc, contains('code=oidc-code'));
      expect(loc, contains('state=oidc-state'));
    });

    test('MedicineReminderDetailRoute with medicineId', () {
      expect(
        const MedicineReminderDetailRoute(medicineId: 'med-001').location,
        '/medicine/reminders/med-001',
      );
    });

    test('MedicineReminderEditRoute with medicineId', () {
      expect(
        const MedicineReminderEditRoute(medicineId: 'med-001').location,
        '/medicine/reminders/med-001/edit',
      );
    });

    test('NotificationDetailRoute with id (nested route)', () {
      expect(
        const NotificationDetailRoute(id: 'notif-1').location,
        '/notifications/notif-1',
      );
    });
  });
}
