import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/auth/auth.dart';
import 'package:luminous/core/router/external_url_launcher.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/login/login.dart';
import 'package:luminous/features/auth/presentation/providers/oauth/oauth_login.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import 'test_helpers.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  testWidgets('Login page submits password login and updates session', (
    tester,
  ) async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestAuthApp(
          router: GoRouter(
            initialLocation: '/login',
            routes: [
              GoRoute(
                path: '/login',
                builder: (context, state) => const LoginPage(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText).at(0), 'user@example.com');
    await tester.enterText(find.byType(EditableText).at(1), 'Password123');
    await tester.tap(find.widgetWithText(FButton, '登录'));
    await tester.pumpAndSettle();

    expect(remote.loginEmail, 'user@example.com');
    expect(remote.loginPassword, 'Password123');
    expect(remote.loginCode, isNull);
    expect(container.read(authSessionProvider).isAuthenticated, isTrue);
    expect(
      container.read(authSessionProvider).userSnapshot?.email,
      'user@example.com',
    );
  });

  testWidgets('Login page returns to returnTo after password login', (
    tester,
  ) async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestAuthApp(
          router: GoRouter(
            initialLocation: '/login?return-to=/settings',
            routes: [
              GoRoute(
                path: '/login',
                builder: (context, state) =>
                    LoginPage(returnTo: state.uri.queryParameters['return-to']),
              ),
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

    await tester.enterText(find.byType(EditableText).at(0), 'user@example.com');
    await tester.enterText(find.byType(EditableText).at(1), 'Password123');
    await tester.tap(find.widgetWithText(FButton, '登录'));
    await tester.pumpAndSettle();

    expect(remote.loginEmail, 'user@example.com');
    expect(container.read(authSessionProvider).isAuthenticated, isTrue);
    expect(find.text('settings-page'), findsOneWidget);
  });

  testWidgets(
    'Login page leaves the login route after password login without returnTo',
    (tester) async {
      // Sign-out and the "go to login" links navigate to a bare `/login`
      // (no `return-to` query), so post-login navigation must not depend on
      // that hint being present.
      final remote = FakeLucentAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(remote)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestAuthApp(
            router: GoRouter(
              initialLocation: '/login',
              routes: [
                GoRoute(
                  path: '/login',
                  builder: (context, state) => const LoginPage(),
                ),
                GoRoute(
                  path: '/',
                  builder: (context, state) =>
                      const Scaffold(body: Text('home-page')),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.enterText(
        find.byType(EditableText).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(EditableText).at(1), 'Password123');
      await tester.tap(find.widgetWithText(FButton, '登录'));
      await tester.pumpAndSettle();

      expect(container.read(authSessionProvider).isAuthenticated, isTrue);
      expect(find.byType(LoginPage), findsNothing);
      expect(find.text('home-page'), findsOneWidget);
    },
  );

  testWidgets('Login page sends code in code mode', (tester) async {
    final remote = FakeLucentAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(remote)],
        child: TestAuthApp(
          router: GoRouter(
            initialLocation: '/login',
            routes: [
              GoRoute(
                path: '/login',
                builder: (context, state) => const LoginPage(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('验证码'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'code@example.com');
    await tester.tap(find.text('发送验证码'));
    await tester.pumpAndSettle();

    expect(remote.sentCodeEmail, 'code@example.com');
    expect(remote.sentCodeScene, AuthVerificationScene.login);
  });

  testWidgets('Login page shows configured OIDC providers and opens browser', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final remote = FakeLucentAuthRepository();
    final launcher = _FakeExternalUrlLauncher();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(remote),
          externalUrlLauncherProvider.overrideWithValue(launcher),
        ],
        child: TestAuthApp(
          router: GoRouter(
            initialLocation: '/login',
            routes: [
              GoRoute(
                path: '/login',
                builder: (context, state) => const LoginPage(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('logto-login-start-button')), findsOneWidget);
    expect(
      find.byKey(const Key('pocket-id-login-start-button')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('logto-login-start-button')));
    await tester.pumpAndSettle();

    expect(remote.createOAuthAuthorizeCalled, isTrue);
    expect(remote.authorizeProvider, OAuthProviderId.logto);
    expect(
      launcher.openedUri.toString(),
      'https://auth.example.com/authorize?state=state-logto',
    );
    // 未配置深链时使用本地 loopback 回调，不出现粘贴链接/授权码入口。
    final callbackUri = Uri.parse(remote.oauthAuthorizeCallbackUri!);
    expect(callbackUri.scheme, 'http');
    expect(callbackUri.host, '127.0.0.1');
    expect(callbackUri.port, greaterThan(0));
    expect(callbackUri.path, '/login/oauth/logto');
    expect(find.byKey(const Key('oauth-callback-input')), findsNothing);
    expect(find.byKey(const Key('oauth-complete-button')), findsNothing);

    // 卸载登录页时释放 loopback 端口。
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('Login page handles OAuth callback route parameters', (
    tester,
  ) async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);
    await container
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.pocketId,
          callbackUri: 'https://app.example.com/login/oauth/pocket-id',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestAuthApp(
          router: GoRouter(
            initialLocation:
                '/login/oauth/pocket-id?code=c1&state=state-pocket-id',
            routes: [
              GoRoute(
                path: '/login/oauth/pocket-id',
                builder: (context, state) => LoginPage(
                  oauthProvider: OAuthProviderId.pocketId,
                  oauthCode: state.uri.queryParameters['code'],
                  oauthState: state.uri.queryParameters['state'],
                ),
              ),
              GoRoute(path: '/', builder: (context, state) => const SizedBox()),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(remote.oauthCallbackProvider, OAuthProviderId.pocketId);
    expect(remote.oauthCallbackCode, 'c1');
    expect(remote.oauthCallbackState, 'state-pocket-id');
    expect(container.read(authSessionProvider).isAuthenticated, isTrue);
  });
}

class _FakeExternalUrlLauncher extends ExternalUrlLauncher {
  Uri? openedUri;

  @override
  Future<bool> open(Uri uri) async {
    openedUri = uri;
    return true;
  }
}
