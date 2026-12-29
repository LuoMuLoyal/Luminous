import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/client/dio_client.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/features/auth/data/datasources/auth.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/shared/domain/failure.dart';

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter();

  int statusCode = 200;
  Object? body;
  String? lastPath;
  Map<String, dynamic>? lastBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    lastPath = options.path;
    lastBody = switch (options.data) {
      final Map<String, dynamic> map => Map<String, dynamic>.from(map),
      final String json => jsonDecode(json) as Map<String, dynamic>?,
      _ => null,
    };

    final json = body != null ? utf8.encode(jsonEncode(body)) : <int>[];
    // 错误响应走 RFC 9457 Problem Details，媒体类型必须是
    // `application/problem+json`；成功响应是普通 JSON。
    final isError = statusCode >= 400;
    return ResponseBody(
      Stream.value(Uint8List.fromList(json)),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[
          isError ? 'application/problem+json' : 'application/json',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemStore implements LucentSessionStore {
  LucentSessionTokens? _tokens;
  @override
  Future<LucentSessionTokens?> read() async => _tokens;
  @override
  Future<String?> readAccessToken() async => _tokens?.accessToken;
  @override
  Future<String?> readRefreshToken() async => _tokens?.refreshToken;
  @override
  Future<void> write(LucentSessionTokens t) async => _tokens = t;
  @override
  Future<void> clear() async => _tokens = null;
}

/// Resolves a repository task, returning the Right value and failing the
/// test when the repository reports a Left.
Future<T> _right<T>(TaskEither<LucentFailure, T> task) async {
  final result = await task.run();
  return result.fold(
    (failure) => fail('expected Right, got $failure'),
    (value) => value,
  );
}

Map<String, dynamic> _loginResponse({
  String accessToken = 'at-1',
  String refreshToken = 'rt-1',
  String userId = 'u-1',
  String email = 'test@example.com',
  String nickname = 'TestUser',
}) {
  return <String, dynamic>{
    'user': <String, dynamic>{
      'id': userId,
      'email': email,
      'nickname': nickname,
      'avatar': null,
      'isEmailVerified': false,
      'emailVerifiedAt': null,
      'lastLoginAt': null,
      'linkedIdentities': <dynamic>[],
      'createdAt': '2026-06-10T08:00:00.000Z',
      'updatedAt': '2026-06-10T08:00:00.000Z',
    },
    'tokens': <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresIn': 3600,
    },
  };
}

Map<String, dynamic> _accountDto({
  String id = 'u-1',
  String email = 'test@example.com',
  String nickname = 'TestUser',
  String? avatar,
  String? emailVerifiedAt,
  bool hasPassword = true,
  String? lastLoginAt,
  List<Map<String, dynamic>> linkedIdentities = const [],
}) {
  return <String, dynamic>{
    'id': id,
    'email': email,
    'nickname': nickname,
    'avatar': avatar,
    'emailVerifiedAt': emailVerifiedAt,
    'hasPassword': hasPassword,
    'lastLoginAt': lastLoginAt,
    'linkedIdentities': linkedIdentities,
    'createdAt': '2026-06-10T08:00:00.000Z',
    'updatedAt': '2026-06-10T08:00:00.000Z',
  };
}

void main() {
  group('LucentAuthRepository — extended', () {
    late _MockAdapter adapter;
    late _MemStore store;
    late LucentClient client;
    late LucentAuthRepository dataSource;

    setUp(() {
      adapter = _MockAdapter();
      store = _MemStore();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
        ..httpClientAdapter = adapter;
      client = LucentClient(LucentApi(dio: dio));
      dataSource = LucentAuthRepository(
        client,
        store,
        // Token rotation is exercised by the AuthInterceptor tests; this
        // default stub only keeps the constructor satisfied. The refreshSession
        // test below installs its own stub.
        () async => const LucentSessionTokens(
          accessToken: 'stub-at',
          refreshToken: 'stub-rt',
        ),
      );
    });

    // ─── OAuth providers ─────────────────────────────────────────────
    group('listAuthProviders', () {
      test('maps configured providers and skips unknown ids', () async {
        adapter.body = <String, dynamic>{
          'providers': [
            {'id': 'logto', 'kind': 'oauth'},
            {'id': 'pocket-id', 'kind': 'passkey'},
            {'id': 'legacy', 'kind': 'oauth'},
          ],
        };

        final providers = await _right(dataSource.listAuthProviders());

        expect(adapter.lastPath, '/api/v1/auth/providers');
        expect(providers.map((provider) => provider.id), [
          OAuthProviderId.logto,
          OAuthProviderId.pocketId,
        ]);
        expect(providers.map((provider) => provider.kind), [
          AuthProviderKind.oauth,
          AuthProviderKind.passkey,
        ]);
      });
    });

    // ─── OAuth login ─────────────────────────────────────────────────
    group('loginWithOAuth', () {
      test('uses provider path, persists tokens and returns session', () async {
        adapter.body = _loginResponse(
          accessToken: 'oauth-at',
          refreshToken: 'oauth-rt',
        );

        final session = await _right(
          dataSource.loginWithOAuth(
            OAuthProviderId.pocketId,
            code: 'oidc-code',
            state: 'oidc-state',
          ),
        );

        expect(adapter.lastPath, '/api/v1/auth/oauth/pocket-id/callback');
        expect(session.accessToken, 'oauth-at');
        expect(session.refreshToken, 'oauth-rt');
        final stored = await store.read();
        expect(stored?.accessToken, 'oauth-at');
      });

      test('trims code and state', () async {
        adapter.body = _loginResponse();

        await _right(
          dataSource.loginWithOAuth(
            OAuthProviderId.logto,
            code: '  oidc_code  ',
            state: '  oidc_state  ',
          ),
        );

        expect(adapter.lastBody?['code'], 'oidc_code');
        expect(adapter.lastBody?['state'], 'oidc_state');
      });
    });

    // ─── OAuth authorize URL creation ────────────────────────────────
    group('createOAuthAuthorizeUrl', () {
      test('sends provider path, callbackUri and maps response', () async {
        adapter.body = <String, dynamic>{
          'authorizeUrl': 'https://auth.example.com/oidc/auth?state=st',
          'state': 'st',
          'expiresIn': 300,
          'callbackUri': 'https://app.example.com/login/oauth/logto',
        };

        final result = await _right(
          dataSource.createOAuthAuthorizeUrl(
            OAuthProviderId.logto,
            callbackUri: '  https://app.example.com/login/oauth/logto  ',
          ),
        );

        expect(adapter.lastPath, '/api/v1/auth/oauth/logto/authorize');
        expect(
          adapter.lastBody?['callbackUri'],
          'https://app.example.com/login/oauth/logto',
        );
        expect(result.authorizeUrl, isNotEmpty);
        expect(result.state, 'st');
        expect(result.callbackUri, 'https://app.example.com/login/oauth/logto');
      });

      test('omits callbackUri when null or whitespace', () async {
        adapter.body = <String, dynamic>{
          'authorizeUrl': 'https://auth.example.com/oidc/auth',
          'state': 'st',
          'expiresIn': 300,
        };

        await _right(
          dataSource.createOAuthAuthorizeUrl(
            OAuthProviderId.pocketId,
            callbackUri: '   ',
          ),
        );
        expect(adapter.lastBody ?? {}, isEmpty);
      });
    });

    // ─── logout ──────────────────────────────────────────────────────
    group('logout', () {
      test(
        'sends logout request with refresh token and clears store',
        () async {
          await store.write(
            const LucentSessionTokens(
              accessToken: 'at-1',
              refreshToken: 'rt-1',
            ),
          );
          adapter.body = null;

          await _right(dataSource.logout());

          expect(await store.read(), isNull);
        },
      );

      test('clears store without API call when no refresh token', () async {
        // Store is already empty
        await _right(dataSource.logout());

        expect(await store.read(), isNull);
      });

      test('clears store when refresh token is empty string', () async {
        await store.write(
          const LucentSessionTokens(accessToken: 'at-1', refreshToken: ''),
        );

        await _right(dataSource.logout());

        expect(await store.read(), isNull);
      });
    });

    // ─── refreshSession ──────────────────────────────────────────────
    group('refreshSession', () {
      test('writes fresh tokens and returns the refreshed session', () async {
        // Only the post-refresh account fetch hits the adapter: the token
        // rotation is performed by the injected refresh callback.
        adapter.body = _accountDto();
        dataSource = LucentAuthRepository(
          client,
          store,
          // The token rotation itself lives in the Dio client's coalesced
          // refresh path (covered by the AuthInterceptor tests); here it is
          // stubbed to keep the repository's write + compose behaviour under
          // test.
          () async => const LucentSessionTokens(
            accessToken: 'new-at',
            refreshToken: 'new-rt',
          ),
        );

        final session = await _right(
          dataSource.refreshSession(refreshToken: 'old-rt'),
        );

        expect(session.accessToken, 'new-at');
        expect(session.refreshToken, 'new-rt');
        expect(session.user.id, 'u-1');
        final stored = await store.read();
        expect(stored?.accessToken, 'new-at');
        expect(stored?.refreshToken, 'new-rt');
      });
    });

    // ─── register ────────────────────────────────────────────────────
    group('register', () {
      test('returns session on success', () async {
        adapter.body = <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'u-reg',
            'email': 'new@example.com',
            'nickname': 'NewUser',
            'avatar': null,
            'isEmailVerified': false,
            'emailVerifiedAt': null,
            'lastLoginAt': null,
            'linkedIdentities': <dynamic>[],
            'createdAt': '2026-06-10T08:00:00.000Z',
            'updatedAt': '2026-06-10T08:00:00.000Z',
          },
          'tokens': <String, dynamic>{
            'accessToken': 'at-reg',
            'refreshToken': 'rt-reg',
            'expiresIn': 3600,
          },
        };

        final session = await _right(
          dataSource.register(
            email: 'new@example.com',
            password: 'Pass123',
            code: '123456',
          ),
        );

        expect(session.user.id, 'u-reg');
        expect(session.accessToken, 'at-reg');
        expect(session.refreshToken, 'rt-reg');
        expect(session.expiresInSeconds, 3600);
      });

      test('includes nickname when provided', () async {
        adapter.body = <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'u-reg',
            'email': 'new@example.com',
            'nickname': 'CustomNick',
            'avatar': null,
            'isEmailVerified': false,
            'emailVerifiedAt': null,
            'lastLoginAt': null,
            'linkedIdentities': <dynamic>[],
            'createdAt': '2026-06-10T08:00:00.000Z',
            'updatedAt': '2026-06-10T08:00:00.000Z',
          },
          'tokens': <String, dynamic>{
            'accessToken': 'at',
            'refreshToken': 'rt',
            'expiresIn': 3600,
          },
        };

        await _right(
          dataSource.register(
            email: 'new@example.com',
            password: 'Pass123',
            code: '123456',
            nickname: 'CustomNick',
          ),
        );

        expect(adapter.lastBody?['nickname'], 'CustomNick');
      });

      test('omits nickname when null', () async {
        adapter.body = <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'u-reg',
            'email': 'new@example.com',
            'nickname': null,
            'avatar': null,
            'isEmailVerified': false,
            'emailVerifiedAt': null,
            'lastLoginAt': null,
            'linkedIdentities': <dynamic>[],
            'createdAt': '2026-06-10T08:00:00.000Z',
            'updatedAt': '2026-06-10T08:00:00.000Z',
          },
          'tokens': <String, dynamic>{
            'accessToken': 'at',
            'refreshToken': 'rt',
            'expiresIn': 3600,
          },
        };

        await _right(
          dataSource.register(
            email: 'new@example.com',
            password: 'Pass123',
            code: '123456',
          ),
        );

        expect(adapter.lastBody?['nickname'], isNull);
      });

      test('omits nickname when empty string after trim', () async {
        adapter.body = <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'u-reg',
            'email': 'new@example.com',
            'nickname': null,
            'avatar': null,
            'isEmailVerified': false,
            'emailVerifiedAt': null,
            'lastLoginAt': null,
            'linkedIdentities': <dynamic>[],
            'createdAt': '2026-06-10T08:00:00.000Z',
            'updatedAt': '2026-06-10T08:00:00.000Z',
          },
          'tokens': <String, dynamic>{
            'accessToken': 'at',
            'refreshToken': 'rt',
            'expiresIn': 3600,
          },
        };

        await _right(
          dataSource.register(
            email: 'new@example.com',
            password: 'Pass123',
            code: '123456',
            nickname: '   ',
          ),
        );

        expect(adapter.lastBody?['nickname'], isNull);
      });

      test('trims email, password, and code', () async {
        adapter.body = <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'u-reg',
            'email': 'new@example.com',
            'nickname': null,
            'avatar': null,
            'isEmailVerified': false,
            'emailVerifiedAt': null,
            'lastLoginAt': null,
            'linkedIdentities': <dynamic>[],
            'createdAt': '2026-06-10T08:00:00.000Z',
            'updatedAt': '2026-06-10T08:00:00.000Z',
          },
          'tokens': <String, dynamic>{
            'accessToken': 'at',
            'refreshToken': 'rt',
            'expiresIn': 3600,
          },
        };

        await _right(
          dataSource.register(
            email: '  new@example.com  ',
            password: '  Pass123  ',
            code: '  123456  ',
          ),
        );

        expect(adapter.lastBody?['email'], 'new@example.com');
        expect(adapter.lastBody?['password'], 'Pass123');
        expect(adapter.lastBody?['code'], '123456');
      });
    });

    // ─── fetchAccount ────────────────────────────────────────────────
    group('fetchAccount — extended', () {
      test('parses linked identities', () async {
        adapter.body = _accountDto(
          linkedIdentities: [
            <String, dynamic>{
              'id': 'id-1',
              'provider': 'logto',
              'email': 'wx@example.com',
              'emailVerifiedAt': '2026-07-01T00:00:00.000Z',
              'linkedAt': '2026-07-01T00:00:00.000Z',
            },
            <String, dynamic>{
              'id': 'id-2',
              'provider': 'apple',
              'email': null,
              'emailVerifiedAt': null,
              'linkedAt': '2026-07-02T00:00:00.000Z',
            },
          ],
        );

        final user = await _right(dataSource.fetchAccount());

        expect(user.linkedIdentities, hasLength(2));
        expect(user.linkedIdentities[0].provider, 'logto');
        expect(user.linkedIdentities[0].email, 'wx@example.com');
        expect(user.linkedIdentities[0].emailVerifiedAt, isNotNull);
        expect(user.linkedIdentities[1].provider, 'apple');
        expect(user.linkedIdentities[1].email, isNull);
        expect(user.linkedIdentities[1].emailVerifiedAt, isNull);
      });

      test('parses emailVerifiedAt when present', () async {
        adapter.body = _accountDto(emailVerifiedAt: '2026-07-01T00:00:00.000Z');

        final user = await _right(dataSource.fetchAccount());
        expect(user.emailVerifiedAt, isNotNull);
        expect(user.emailVerified, isTrue);
      });

      test('emailVerified is false when emailVerifiedAt is null', () async {
        adapter.body = _accountDto(emailVerifiedAt: null);

        final user = await _right(dataSource.fetchAccount());
        expect(user.emailVerifiedAt, isNull);
        expect(user.emailVerified, isFalse);
      });

      test('parses lastLoginAt when present', () async {
        adapter.body = _accountDto(lastLoginAt: '2026-07-10T12:00:00.000Z');

        final user = await _right(dataSource.fetchAccount());
        expect(user.lastLoginAt, isNotNull);
      });

      test('parses empty linked identities list', () async {
        adapter.body = _accountDto();

        final user = await _right(dataSource.fetchAccount());
        expect(user.linkedIdentities, isEmpty);
      });
    });

    // ─── sendVerificationCode ────────────────────────────────────────
    group('sendVerificationCode — extended', () {
      test('trims email', () async {
        adapter.body = <String, dynamic>{'cooldown': 60, 'message': '已发送'};

        await _right(
          dataSource.sendVerificationCode(
            email: '  test@example.com  ',
            scene: AuthVerificationScene.register,
          ),
        );

        expect(adapter.lastBody?['email'], 'test@example.com');
      });

      test('passes scene correctly for setPassword', () async {
        adapter.body = <String, dynamic>{'cooldown': 30, 'message': '已发送'};

        await _right(
          dataSource.sendVerificationCode(
            email: 'test@example.com',
            scene: AuthVerificationScene.setPassword,
          ),
        );

        expect(
          adapter.lastBody?['scene'],
          SendVerificationCodeRequestSceneEnum.setPassword.value,
        );
      });

      test('passes scene correctly for changeEmail', () async {
        adapter.body = <String, dynamic>{'cooldown': 30, 'message': '已发送'};

        await _right(
          dataSource.sendVerificationCode(
            email: 'test@example.com',
            scene: AuthVerificationScene.changeEmail,
          ),
        );

        expect(
          adapter.lastBody?['scene'],
          SendVerificationCodeRequestSceneEnum.changeEmail.value,
        );
      });
    });

    // ─── resetPassword ───────────────────────────────────────────────
    group('resetPassword', () {
      test('completes without error on success', () async {
        adapter.body = null;

        await _right(
          dataSource.resetPassword(
            email: 'test@example.com',
            code: '123456',
            password: 'NewPass123',
          ),
        );

        expect(adapter.lastBody?['email'], 'test@example.com');
        expect(adapter.lastBody?['code'], '123456');
        expect(adapter.lastBody?['password'], 'NewPass123');
      });

      test('trims email, code and password', () async {
        adapter.body = null;

        await _right(
          dataSource.resetPassword(
            email: '  test@example.com  ',
            code: '  123456  ',
            password: '  NewPass123  ',
          ),
        );

        expect(adapter.lastBody?['email'], 'test@example.com');
        expect(adapter.lastBody?['code'], '123456');
        expect(adapter.lastBody?['password'], 'NewPass123');
      });
    });

    // ─── forgotPassword ──────────────────────────────────────────────
    group('forgotPassword', () {
      test('returns cooldown message', () async {
        adapter.body = <String, dynamic>{'cooldown': 120, 'message': '重置链接已发送'};

        final result = await _right(
          dataSource.forgotPassword(email: 'test@example.com'),
        );

        expect(result.cooldownSeconds, 120);
        expect(result.message, '重置链接已发送');
      });

      test('trims email', () async {
        adapter.body = <String, dynamic>{'cooldown': 60, 'message': '已发送'};

        await _right(dataSource.forgotPassword(email: '  test@example.com  '));
        expect(adapter.lastBody?['email'], 'test@example.com');
      });
    });

    // ─── updateAccountProfile ────────────────────────────────────────
    group('updateAccountProfile', () {
      test('returns updated AuthUser', () async {
        adapter.body = _accountDto(
          nickname: 'UpdatedNick',
          avatar: 'https://cdn.example.com/avatar.png',
        );

        final user = await _right(
          dataSource.updateAccountProfile(
            nickname: 'UpdatedNick',
            avatar: 'https://cdn.example.com/avatar.png',
          ),
        );

        expect(user.nickname, 'UpdatedNick');
        expect(user.avatar, 'https://cdn.example.com/avatar.png');
      });

      test('trims nickname and avatar', () async {
        adapter.body = _accountDto();

        await _right(
          dataSource.updateAccountProfile(
            nickname: '  NewNick  ',
            avatar: '  https://cdn.example.com/a.png  ',
          ),
        );

        expect(adapter.lastBody?['nickname'], 'NewNick');
        expect(adapter.lastBody?['avatar'], 'https://cdn.example.com/a.png');
      });

      test('passes null values', () async {
        adapter.body = _accountDto();

        await _right(dataSource.updateAccountProfile());

        expect(adapter.lastBody?['nickname'], isNull);
        expect(adapter.lastBody?['avatar'], isNull);
      });
    });

    // ─── changePassword ──────────────────────────────────────────────
    group('changePassword', () {
      test('clears session store after password change', () async {
        await store.write(
          const LucentSessionTokens(accessToken: 'at-1', refreshToken: 'rt-1'),
        );

        adapter.body = null;

        await _right(
          dataSource.changePassword(
            password: 'OldPass123',
            newPassword: 'NewPass456',
          ),
        );

        expect(await store.read(), isNull);
      });

      test('trims passwords', () async {
        adapter.body = null;

        await _right(
          dataSource.changePassword(
            password: '  OldPass123  ',
            newPassword: '  NewPass456  ',
          ),
        );

        expect(adapter.lastBody?['password'], 'OldPass123');
        expect(adapter.lastBody?['newPassword'], 'NewPass456');
      });
    });

    // ─── changeEmail ─────────────────────────────────────────────────
    group('changeEmail', () {
      test('returns user with updated email and emailVerifiedAt', () async {
        adapter.body = <String, dynamic>{
          'email': 'new@example.com',
          'emailVerifiedAt': '2026-07-11T00:00:00.000Z',
        };

        final currentUser = AuthUser(
          id: 'u-1',
          email: 'old@example.com',
          nickname: 'TestUser',
          avatar: null,
          emailVerifiedAt: null,
          createdAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
          updatedAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
        );

        final result = await _right(
          dataSource.changeEmail(
            newEmail: 'new@example.com',
            code: '123456',
            password: 'current-password',
            currentUser: currentUser,
          ),
        );

        expect(result.email, 'new@example.com');
        expect(result.emailVerifiedAt, isNotNull);
        // Other fields preserved from currentUser
        expect(result.id, 'u-1');
        expect(result.nickname, 'TestUser');
      });

      test('trims newEmail and code', () async {
        adapter.body = <String, dynamic>{
          'email': 'new@example.com',
          'emailVerifiedAt': '2026-07-11T00:00:00.000Z',
        };

        final currentUser = AuthUser(
          id: 'u-1',
          email: 'old@example.com',
          nickname: 'TestUser',
          avatar: null,
          emailVerifiedAt: null,
          createdAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
          updatedAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
        );

        await _right(
          dataSource.changeEmail(
            newEmail: '  new@example.com  ',
            code: '  123456  ',
            password: '  current-password  ',
            currentUser: currentUser,
          ),
        );

        expect(adapter.lastBody?['newEmail'], 'new@example.com');
        expect(adapter.lastBody?['code'], '123456');
      });

      test('returns null emailVerifiedAt when date is malformed', () async {
        adapter.body = <String, dynamic>{
          'email': 'new@example.com',
          'emailVerifiedAt': 'not-a-date',
        };

        final currentUser = AuthUser(
          id: 'u-1',
          email: 'old@example.com',
          nickname: 'TestUser',
          avatar: null,
          emailVerifiedAt: null,
          createdAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
          updatedAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
        );

        final result = await _right(
          dataSource.changeEmail(
            newEmail: 'new@example.com',
            code: '123456',
            password: 'current-password',
            currentUser: currentUser,
          ),
        );

        expect(result.email, 'new@example.com');
        expect(result.emailVerifiedAt, isNull);
      });

      test('returns null emailVerifiedAt when date is empty string', () async {
        adapter.body = <String, dynamic>{
          'email': 'new@example.com',
          'emailVerifiedAt': '',
        };

        final currentUser = AuthUser(
          id: 'u-1',
          email: 'old@example.com',
          nickname: 'TestUser',
          avatar: null,
          emailVerifiedAt: null,
          createdAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
          updatedAt: DateTime.parse('2026-06-10T08:00:00.000Z'),
        );

        final result = await _right(
          dataSource.changeEmail(
            newEmail: 'new@example.com',
            code: '123456',
            password: 'current-password',
            currentUser: currentUser,
          ),
        );

        expect(result.email, 'new@example.com');
        expect(result.emailVerifiedAt, isNull);
      });
    });

    // ─── deleteAccount ───────────────────────────────────────────────
    group('deleteAccount', () {
      test('clears session store after deletion', () async {
        await store.write(
          const LucentSessionTokens(accessToken: 'at-1', refreshToken: 'rt-1'),
        );

        adapter.body = null;

        await _right(dataSource.deleteAccount(password: 'Pass123'));

        expect(await store.read(), isNull);
      });

      test('trims password', () async {
        adapter.body = null;

        await _right(dataSource.deleteAccount(password: '  Pass123  '));
        expect(adapter.lastBody?['password'], 'Pass123');
      });
    });

    // ─── unlinkIdentity ──────────────────────────────────────────────
    group('unlinkIdentity', () {
      test('returns AuthUser after unlinking', () async {
        adapter.body = _accountDto(linkedIdentities: []);

        final user = await _right(
          dataSource.unlinkIdentity(
            identityId: 'id-1',
            password: 'current-password',
          ),
        );

        expect(user.id, 'u-1');
        expect(user.linkedIdentities, isEmpty);
      });
    });

    // ─── _authUserFromAccount edge cases ─────────────────────────────
    group('_authUserFromAccount edge cases', () {
      test('handles null avatar and null emailVerifiedAt', () async {
        adapter.body = _accountDto(avatar: null, emailVerifiedAt: null);

        final user = await _right(dataSource.fetchAccount());

        expect(user.avatar, isNull);
        expect(user.emailVerifiedAt, isNull);
      });

      test('handles hasPassword false', () async {
        adapter.body = _accountDto(hasPassword: false);

        final user = await _right(dataSource.fetchAccount());
        expect(user.hasPassword, isFalse);
      });

      test('handles empty linkedIdentities', () async {
        adapter.body = _accountDto(linkedIdentities: []);

        final user = await _right(dataSource.fetchAccount());
        expect(user.linkedIdentities, isEmpty);
      });

      test('parses emailVerifiedAt as DateTime', () async {
        adapter.body = _accountDto(emailVerifiedAt: '2026-07-01T12:30:00.000Z');

        final user = await _right(dataSource.fetchAccount());
        expect(
          user.emailVerifiedAt,
          equals(DateTime.parse('2026-07-01T12:30:00.000Z')),
        );
      });

      test('returns null emailVerifiedAt when date is malformed', () async {
        adapter.body = _accountDto(emailVerifiedAt: 'invalid-date');

        final user = await _right(dataSource.fetchAccount());
        expect(user.emailVerifiedAt, isNull);
      });

      test('returns null lastLoginAt when date is malformed', () async {
        adapter.body = _accountDto(lastLoginAt: 'not-a-date');

        final user = await _right(dataSource.fetchAccount());
        expect(user.lastLoginAt, isNull);
      });
    });

    // ─── login with code instead of password ─────────────────────────
    group('login — code flow', () {
      test('passes null password when empty after trim', () async {
        adapter.body = _loginResponse();

        await _right(
          dataSource.login(
            email: 'test@example.com',
            password: '   ',
            code: '123456',
          ),
        );

        expect(adapter.lastBody?['password'], isNull);
        expect(adapter.lastBody?['code'], '123456');
      });

      test('passes null code when empty after trim', () async {
        adapter.body = _loginResponse();

        await _right(
          dataSource.login(
            email: 'test@example.com',
            password: 'Pass123',
            code: '   ',
          ),
        );

        expect(adapter.lastBody?['code'], isNull);
        expect(adapter.lastBody?['password'], 'Pass123');
      });

      test('passes null password and code when both null', () async {
        adapter.body = _loginResponse();

        await _right(
          dataSource.login(
            email: 'test@example.com',
            password: null,
            code: null,
          ),
        );

        expect(adapter.lastBody?['password'], isNull);
        expect(adapter.lastBody?['code'], isNull);
      });
    });
  });
}
