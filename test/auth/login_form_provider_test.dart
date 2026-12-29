import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/auth/auth.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/providers/oauth/oauth_login.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/kv_test_store.dart';
import 'test_helpers.dart';

void main() {
  setUp(() {
    KvTestStore.install();
  });

  test('loadProviders exposes configured providers from Lucent', () async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container.read(oauthLoginProvider.notifier).loadProviders();

    final state = container.read(oauthLoginProvider);
    expect(remote.listProvidersCalled, isTrue);
    expect(state.providersLoaded, isTrue);
    expect(state.providers.map((provider) => provider.id), [
      OAuthProviderId.logto,
      OAuthProviderId.pocketId,
    ]);
    expect(state.providers.last.kind, AuthProviderKind.passkey);
  });

  test('loadProviders tolerates an empty provider list', () async {
    final remote = FakeLucentAuthRepository()..providers = const [];
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container.read(oauthLoginProvider.notifier).loadProviders();

    final state = container.read(oauthLoginProvider);
    expect(state.providers, isEmpty);
    expect(state.error, isNull);
  });

  test('startOAuthLogin requests an authorize URL for the provider', () async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    final authorize = await container
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.pocketId,
          callbackUri: 'https://app.example.com/login/oauth/pocket-id',
        );

    expect(authorize, isNotNull);
    expect(remote.createOAuthAuthorizeCalled, isTrue);
    expect(remote.authorizeProvider, OAuthProviderId.pocketId);
    expect(
      remote.oauthAuthorizeCallbackUri,
      'https://app.example.com/login/oauth/pocket-id',
    );
    final state = container.read(oauthLoginProvider);
    expect(state.activeProvider, OAuthProviderId.pocketId);
    expect(authorize!.state, 'state-pocket-id');
    expect(state.isStarting, isFalse);
  });

  test(
    'completeOAuthLogin exchanges the code and applies the session',
    () async {
      final remote = FakeLucentAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(remote)],
      );
      addTearDown(container.dispose);

      await container
          .read(oauthLoginProvider.notifier)
          .startOAuthLogin(
            OAuthProviderId.logto,
            callbackUri: 'https://app.example.com/login/oauth/logto',
          );

      final session = await container
          .read(oauthLoginProvider.notifier)
          .completeOAuthLogin(
            provider: OAuthProviderId.logto,
            code: '  auth-code  ',
            state: '  state-logto  ',
          );

      expect(session, isNotNull);
      expect(remote.oauthCallbackProvider, OAuthProviderId.logto);
      expect(remote.oauthCallbackCode, 'auth-code');
      expect(remote.oauthCallbackState, 'state-logto');
      expect(container.read(authSessionProvider).isAuthenticated, isTrue);
      expect(
        container.read(authSessionProvider).userSnapshot?.nickname,
        'OAuthUser',
      );
      expect(container.read(oauthLoginProvider).isCompleting, isFalse);
    },
  );

  test('completeOAuthLogin rejects a state from another login', () async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.logto,
          callbackUri: 'https://app.example.com/login/oauth/logto',
        );

    final session = await container
        .read(oauthLoginProvider.notifier)
        .completeOAuthLogin(
          provider: OAuthProviderId.logto,
          code: 'auth-code',
          state: 'attacker-state',
        );

    expect(session, isNull);
    expect(remote.oauthCallbackProvider, isNull);
    expect(container.read(authSessionProvider).isAuthenticated, isFalse);
    expect(
      container.read(oauthLoginProvider).error?.clientErrorCode,
      ClientErrorCode.oauthStateMismatch,
    );
  });

  test('pending login state survives a controller restart', () async {
    final remote = FakeLucentAuthRepository();
    final first = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );

    await first
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.pocketId,
          callbackUri: 'https://app.example.com/login/oauth/pocket-id',
        );
    first.dispose();

    final second = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(second.dispose);

    final session = await second
        .read(oauthLoginProvider.notifier)
        .completeOAuthLogin(
          provider: OAuthProviderId.pocketId,
          code: 'auth-code',
          state: 'state-pocket-id',
        );

    expect(session, isNotNull);
    expect(second.read(authSessionProvider).isAuthenticated, isTrue);
  });

  test('loadProviders hides providers on a repository failure', () async {
    final remote = FakeLucentAuthRepository()..failListProviders = true;
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container.read(oauthLoginProvider.notifier).loadProviders();

    final state = container.read(oauthLoginProvider);
    expect(remote.listProvidersCalled, isTrue);
    expect(state.providers, isEmpty);
    expect(state.providersLoading, isFalse);
  });

  test('loadProviders accepts a single configured provider', () async {
    final remote = FakeLucentAuthRepository()
      ..providers = const [
        AuthProvider(
          id: OAuthProviderId.pocketId,
          kind: AuthProviderKind.passkey,
        ),
      ];
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container.read(oauthLoginProvider.notifier).loadProviders();

    expect(container.read(oauthLoginProvider).providers.map((p) => p.id), [
      OAuthProviderId.pocketId,
    ]);
  });

  test('startOAuthLogin maps an authorize failure', () async {
    final remote = FakeLucentAuthRepository()
      ..createOAuthAuthorizeFailure = const LucentFailure(
        kind: LucentFailureKind.business,
        message: 'authorize failed',
      );
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    final authorize = await container
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.logto,
          callbackUri: 'https://app.example.com/login/oauth/logto',
        );

    expect(authorize, isNull);
    final state = container.read(oauthLoginProvider);
    expect(state.isStarting, isFalse);
    expect(state.error, isNotNull);
    expect(container.read(oauthPendingStoreProvider).read(), isNull);
  });

  test('completeOAuthLogin maps a callback exchange failure', () async {
    final remote = FakeLucentAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(remote)],
    );
    addTearDown(container.dispose);

    await container
        .read(oauthLoginProvider.notifier)
        .startOAuthLogin(
          OAuthProviderId.logto,
          callbackUri: 'https://app.example.com/login/oauth/logto',
        );
    remote.loginWithOAuthFailure = const LucentFailure(
      kind: LucentFailureKind.authentication,
      message: 'exchange failed',
    );
    final session = await container
        .read(oauthLoginProvider.notifier)
        .completeOAuthLogin(
          provider: OAuthProviderId.logto,
          code: 'auth-code',
          state: 'state-logto',
        );

    expect(session, isNull);
    expect(container.read(authSessionProvider).isAuthenticated, isFalse);
    final state = container.read(oauthLoginProvider);
    expect(state.isCompleting, isFalse);
    expect(state.error, isNotNull);
  });

  test(
    'completeOAuthLogin rejects a callback without a pending login',
    () async {
      final remote = FakeLucentAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(remote)],
      );
      addTearDown(container.dispose);

      final session = await container
          .read(oauthLoginProvider.notifier)
          .completeOAuthLogin(
            provider: OAuthProviderId.logto,
            code: 'auth-code',
            state: 'state-logto',
          );

      expect(session, isNull);
      expect(remote.oauthCallbackProvider, isNull);
      expect(
        container.read(oauthLoginProvider).error?.clientErrorCode,
        ClientErrorCode.oauthStateMismatch,
      );
    },
  );
}
