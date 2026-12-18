import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/network/client/interceptors/auth_interceptor.dart';
import 'package:luminous/core/network/client/interceptors/error_interceptor.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/shared/domain/failure.dart';

// ── In-memory session store ────────────────────────────────────

class _MemorySessionStore implements LucentSessionStore {
  LucentSessionTokens? _tokens;

  @override
  Future<LucentSessionTokens?> read() async => _tokens;

  @override
  Future<String?> readAccessToken() async => _tokens?.accessToken;

  @override
  Future<String?> readRefreshToken() async => _tokens?.refreshToken;

  @override
  Future<void> write(LucentSessionTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
  }
}

// ── Configurable HTTP adapter ──────────────────────────────────

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter();

  /// A queue of responses to return. Each fetch() call pops the first entry.
  /// If empty, returns a default 200 success.
  final List<_MockResponse> _queue = [];

  /// Captured requests for assertions.
  final List<RequestOptions> capturedRequests = [];

  int callCount = 0;

  void enqueue(_MockResponse response) {
    _queue.add(response);
  }

  void enqueueSuccess({int statusCode = 200, Map<String, dynamic>? data}) {
    enqueue(
      _MockResponse(statusCode: statusCode, data: data ?? <String, dynamic>{}),
    );
  }

  void enqueueError({
    required int statusCode,
    Object? data,
    String statusMessage = '',
    String? contentType,
  }) {
    enqueue(
      _MockResponse(
        statusCode: statusCode,
        data: data,
        statusMessage: statusMessage,
        contentType: contentType,
      ),
    );
  }

  void enqueueRefreshSuccess({
    String accessToken = 'new-access-token',
    String refreshToken = 'new-refresh-token',
  }) {
    enqueue(
      _MockResponse(
        statusCode: 200,
        data: {
          'accessToken': accessToken,
          'refreshToken': refreshToken,
          'expiresIn': 3600,
        },
      ),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    capturedRequests.add(options);

    final response = _queue.isNotEmpty ? _queue.removeAt(0) : _MockResponse();

    final body = response.data != null
        ? Uint8List.fromList(utf8.encode(jsonEncode(response.data)))
        : Uint8List(0);

    return ResponseBody(
      body.isNotEmpty ? Stream.value(body) : const Stream.empty(),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [
          response.contentType ??
              (response.statusCode >= 400
                  ? 'application/problem+json'
                  : 'application/json'),
        ],
      },
      statusMessage: response.statusMessage,
    );
  }

  @override
  void close({bool force = false}) {}
}

class _GatedMockAdapter extends _MockAdapter {
  final Completer<void> started = Completer<void>();
  final Completer<void> _gate = Completer<void>();

  void release() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!started.isCompleted) started.complete();
    await _gate.future;
    return super.fetch(options, requestStream, cancelFuture);
  }
}

class _MockResponse {
  _MockResponse({
    this.statusCode = 200,
    this.data,
    this.statusMessage = 'OK',
    this.contentType,
  });

  final int statusCode;
  final Object? data;
  final String statusMessage;
  final String? contentType;
}

/// Adapter implementing the backend's single-use refresh-token rotation: a
/// token may be claimed exactly once, and claiming it issues the next pair.
///
/// Records every claimed token so a test can prove a refresh token was never
/// spent twice — the failure mode that signed users out of live sessions.
class _SingleUseRefreshAdapter implements HttpClientAdapter {
  /// The refresh token currently valid, i.e. not yet claimed.
  String _outstanding = 'rt-1';

  /// Every token a caller presented to the refresh endpoint, in order.
  final List<String> claimedTokens = <String>[];

  /// Emits the moment a refresh call arrives, so a test can let a second
  /// refresh caller start while the first call is still in flight — the exact
  /// interleaving that used to spend the token twice.
  final StreamController<void> _arrived = StreamController<void>.broadcast();

  /// Completes once a refresh call has reached this adapter.
  Future<void> waitForCall() => _arrived.stream.first;

  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    _arrived.add(null);
    // Hold the response past the caller's await so concurrent callers can
    // arrive while this call is still in flight.
    await Future<void>.delayed(Duration.zero);
    // The adapter receives whatever Dio's transformer produced: an encoded
    // String for the refresh call, or the raw map for a request built by hand.
    final rawData = options.data;
    final decoded = rawData is String ? jsonDecode(rawData) : rawData;
    final presented =
        (decoded as Map<String, dynamic>)['refreshToken'] as String;
    claimedTokens.add(presented);

    if (presented != _outstanding) {
      // The token was already claimed (or never existed): the backend answers
      // with a Problem Details 401.
      return ResponseBody(
        Stream.value(
          Uint8List.fromList(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'type': 'https://api.lumos.example/problems/auth/refresh',
                'title': 'Refresh token invalid',
                'detail': 'Session can no longer be refreshed.',
                'code': 'AUTH_REFRESH_TOKEN_INVALID',
              }),
            ),
          ),
        ),
        401,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/problem+json'],
        },
      );
    }

    // Claiming the token spends it and issues the next pair.
    _outstanding = 'rt-${claimedTokens.length + 1}';
    return ResponseBody(
      Stream.value(
        Uint8List.fromList(
          utf8.encode(
            jsonEncode(<String, dynamic>{
              'accessToken': 'at-${claimedTokens.length}',
              'refreshToken': _outstanding,
              'expiresIn': 3600,
            }),
          ),
        ),
      ),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Adapter that always throws [error] — simulates network-level failures
/// (connection refused, timeout, DNS failure) on the refresh endpoint.
class _ThrowingRefreshAdapter implements HttpClientAdapter {
  _ThrowingRefreshAdapter(this.error);

  final DioException error;
  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    throw error;
  }

  @override
  void close({bool force = false}) {}
}

// ── Helpers ────────────────────────────────────────────────────

const _tokenExpiredBody = {
  'type': 'https://api.lumos.example/problems/auth/token-expired',
  'title': 'Authentication token expired',
  'detail': 'The access token has expired.',
  'code': 'AUTH_TOKEN_EXPIRED',
  'retryable': false,
};

const _unauthorizedBody = {
  'type': 'https://api.lumos.example/problems/auth/unauthorized',
  'title': 'Unauthorized',
  'detail': 'The credentials are not accepted.',
  'code': 'AUTH_UNAUTHORIZED',
  'retryable': false,
};

const _authRequiredBody = {
  'type': 'https://api.lumos.example/problems/auth/required',
  'title': 'Authentication required',
  'detail': 'Sign-in is required for this resource.',
  'code': 'AUTH_REQUIRED',
  'retryable': false,
};

const _forbiddenBody = {
  'type': 'https://api.lumos.example/problems/forbidden',
  'title': 'Forbidden',
  'detail': 'You do not have access to this resource.',
  'code': 'FORBIDDEN',
};

void main() {
  group('AuthInterceptor.onRequest', () {
    test('injects Bearer token from session store', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'my-access-token',
          refreshToken: 'my-refresh-token',
        ),
      );

      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        ),
      );

      await dio.get('/api/v1/test');

      expect(adapter.callCount, 1);
      expect(
        adapter.capturedRequests.first.headers['Authorization'],
        'Bearer my-access-token',
      );
    });

    test('sets Accept header to application/json', () async {
      final store = _MemorySessionStore();
      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        ),
      );

      await dio.get('/api/v1/test');

      expect(
        adapter.capturedRequests.first.headers['Accept'],
        'application/json',
      );
    });

    test('injects Accept-Language from localeResolver', () async {
      final store = _MemorySessionStore();
      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
          localeResolver: () => 'zh-CN',
        ),
      );

      await dio.get('/api/v1/test');

      expect(
        adapter.capturedRequests.first.headers['Accept-Language'],
        'zh-CN',
      );
    });

    test('skips Authorization when skipAuthorization extra is set', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'should-not-be-sent',
          refreshToken: 'ref',
        ),
      );

      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        ),
      );

      await dio.get(
        '/api/v1/public',
        options: Options(extra: {'skipAuthorization': true}),
      );

      expect(
        adapter.capturedRequests.first.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('does not inject Authorization when token is null', () async {
      final store = _MemorySessionStore();
      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        ),
      );

      await dio.get('/api/v1/test');

      expect(
        adapter.capturedRequests.first.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('does not overwrite existing Authorization header', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'store-token',
          refreshToken: 'ref',
        ),
      );

      final adapter = _MockAdapter()..enqueueSuccess();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
        ),
      );

      await dio.get(
        '/api/v1/test',
        options: Options(headers: {'Authorization': 'Bearer custom-token'}),
      );

      expect(
        adapter.capturedRequests.first.headers['Authorization'],
        'Bearer custom-token',
      );
    });
  });

  group('AuthInterceptor.onError — token refresh', () {
    test(
      'refreshes token on 401 with tokenExpired and retries successfully',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'expired-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: _tokenExpiredBody,
            statusMessage: 'Unauthorized',
          )
          ..enqueueSuccess(data: {});

        final refreshAdapter = _MockAdapter()..enqueueRefreshSuccess();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
          ),
        );

        final response = await dio.get('/api/v1/test');

        // Original request + retry after refresh
        expect(mainAdapter.callCount, 2);
        expect(refreshAdapter.callCount, 1);
        expect(response.statusCode, 200);

        // New tokens should be stored
        final tokens = await store.read();
        expect(tokens!.accessToken, 'new-access-token');
        expect(tokens.refreshToken, 'new-refresh-token');

        // Retry request should use new token
        final retryRequest = mainAdapter.capturedRequests[1];
        expect(
          retryRequest.headers['Authorization'],
          'Bearer new-access-token',
        );
        expect(retryRequest.extra['hasRetriedAfterRefresh'], true);
      },
    );

    test('does not refresh when skipAuthRefresh is set', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
        ),
      );

      try {
        await dio.get(
          '/api/v1/test',
          options: Options(extra: {'skipAuthRefresh': true}),
        );
      } on DioException {
        // Expected
      }

      expect(mainAdapter.callCount, 1);
      expect(refreshAdapter.callCount, 0);
    });

    test('does not refresh for non-401 status codes', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'some-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 500,
          data: {
            'type': 'https://api.lumos.example/problems/internal-error',
            'title': 'Internal error',
            'detail': 'The server failed to process the request.',
            'code': 'INTERNAL_ERROR',
          },
          statusMessage: 'Internal Server Error',
        );

      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      expect(mainAdapter.callCount, 1);
      expect(refreshAdapter.callCount, 0);
    });

    test('clears session on 401 without AUTH_TOKEN_EXPIRED code without '
        'refreshing', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'bad-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _unauthorizedBody,
          statusMessage: 'Unauthorized',
        );

      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      // A 401 whose Problem Details code is not one a refresh can repair is not
      // a refresh candidate: no refresh attempt, session cleared, callback fired.
      expect(mainAdapter.callCount, 1);
      expect(refreshAdapter.callCount, 0);
      expect(sessionExpiredCalled, isTrue);
      expect(await store.read(), isNull);
    });

    test(
      'refreshes on 401 with AUTH_REQUIRED code and replays the request',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'token-signed-with-a-rotated-key',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: _authRequiredBody,
            statusMessage: 'Unauthorized',
          )
          ..enqueueSuccess(data: {'ok': true});

        final refreshAdapter = _MockAdapter()..enqueueRefreshSuccess();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        final response = await dio.get<Object>('/api/v1/test');

        // AUTH_REQUIRED 是 JWT guard 对「这个 access token 我没法接受」的统一答复
        // （缺头/畸形/签名随 JWT_ACCESS_SECRET 轮换失效）。refresh token 是服务端
        // 存的不透明串，仍然能续期，所以这里要刷新 + 重放，而不是直接登出。
        expect(response.statusCode, 200);
        expect(refreshAdapter.callCount, 1);
        expect(mainAdapter.callCount, 2);
        expect(
          mainAdapter.capturedRequests.last.headers['Authorization'],
          'Bearer new-access-token',
        );
        expect(sessionExpiredCalled, isFalse);
        expect((await store.read())?.accessToken, 'new-access-token');
      },
    );

    test(
      'clears the session on AUTH_REQUIRED when no refresh token is stored',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(accessToken: 'bad-token', refreshToken: ''),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: _authRequiredBody,
            statusMessage: 'Unauthorized',
          );

        final refreshAdapter = _MockAdapter();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected
        }

        // 没有 refresh token 就没有可续期的凭据：不刷、清会话。
        expect(mainAdapter.callCount, 1);
        expect(refreshAdapter.callCount, 0);
        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );

    test('does not refresh for 403 and keeps the session', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'some-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 403,
          data: _forbiddenBody,
          statusMessage: 'Forbidden',
        );

      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      // A 403 is neither a refresh candidate nor a session-clear trigger.
      expect(mainAdapter.callCount, 1);
      expect(refreshAdapter.callCount, 0);
      expect(sessionExpiredCalled, isFalse);
      expect(await store.read(), isNotNull);
    });

    test('passes the original request error when refresh is rejected with '
        'AUTH_REFRESH_TOKEN_INVALID', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      // Refresh endpoint rejects the refresh token.
      final refreshAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: {
            'type':
                'https://api.lumos.example/problems/auth/refresh-token-invalid',
            'title': 'Refresh token invalid',
            'detail': 'The refresh token is invalid.',
            'code': 'AUTH_REFRESH_TOKEN_INVALID',
          },
          statusMessage: 'Unauthorized',
        );

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.addAll(<Interceptor>[
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
        // Mirrors the production chain: ErrorInterceptor maps the error
        // last, so the caller sees a LucentFailure on the original request.
        ErrorInterceptor(),
      ]);

      try {
        await dio.get('/api/v1/test');
        fail('expected a DioException');
      } on DioException catch (error) {
        // The caller receives the ORIGINAL request's error — not the
        // refresh endpoint's failure.
        expect(error.requestOptions.path, '/api/v1/test');
        expect(error.error, isA<LucentFailure>());
        final failure = error.error! as LucentFailure;
        expect(failure.code, 'AUTH_TOKEN_EXPIRED');
      }

      expect(refreshAdapter.callCount, 1);
      expect(sessionExpiredCalled, isTrue);
      expect(await store.read(), isNull);
    });

    test('keeps session when refresh fails with network error', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      final refreshAdapter = _ThrowingRefreshAdapter(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          type: DioExceptionType.connectionError,
          message: 'Connection refused',
        ),
      );

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      expect(refreshAdapter.callCount, 1);
      expect(sessionExpiredCalled, isFalse);
      // Network blip must not force-log-out the user.
      expect(await store.read(), isNotNull);
    });

    test('keeps session when refresh endpoint returns 5xx', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      final refreshAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 500,
          data: {
            'type': 'https://api.lumos.example/problems/internal-error',
            'title': 'Internal error',
            'detail': 'The server failed to process the request.',
            'code': 'INTERNAL_ERROR',
          },
          statusMessage: 'Internal Server Error',
        );

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      expect(refreshAdapter.callCount, 1);
      expect(sessionExpiredCalled, isFalse);
      expect(await store.read(), isNotNull);
    });

    test('keeps session when refresh returns 200 with an empty body', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      // Empty queue → the adapter's default 200 response with an empty body.
      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected — the original 401 passes through.
      }

      // A 200 with no usable body is a transient refresh failure: session is
      // kept, no sign-out, original error reaches the caller.
      expect(refreshAdapter.callCount, 1);
      expect(sessionExpiredCalled, isFalse);
      expect(await store.read(), isNotNull);
    });

    test(
      'does not refresh and clears session on a malformed 401 JSON body',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'bad-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            // Not Problem Details — content type is plain application/json.
            data: {'code': 401001},
            statusMessage: 'Unauthorized',
            contentType: 'application/json',
          );

        final refreshAdapter = _MockAdapter();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected — the interceptor must not let FormatException escape.
        }

        // A malformed 401 body is not a refresh candidate; it still clears the
        // session (plain 401 path) without attempting a refresh.
        expect(mainAdapter.callCount, 1);
        expect(refreshAdapter.callCount, 0);
        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );

    test(
      'does not refresh and clears session on a non-JSON 401 body',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'bad-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: '<html><body>Unauthorized</body></html>',
            statusMessage: 'Unauthorized',
            contentType: 'text/html',
          );

        final refreshAdapter = _MockAdapter();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected — the interceptor must not let FormatException escape.
        }

        expect(mainAdapter.callCount, 1);
        expect(refreshAdapter.callCount, 0);
        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );

    test(
      'does not refresh for 401 with explicitly non-refreshable code',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'bad-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: {
              'type': 'https://api.lumos.example/problems/auth/wrong-password',
              'title': 'Wrong password',
              'detail': 'The password is incorrect.',
              'code': 'AUTH_WRONG_PASSWORD',
            },
            statusMessage: 'Unauthorized',
          );

        final refreshAdapter = _MockAdapter();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected
        }

        expect(refreshAdapter.callCount, 0);
        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );

    test('clears session when no refresh token in store', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: '',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      final refreshAdapter = _MockAdapter();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      expect(mainAdapter.callCount, 1);
      expect(refreshAdapter.callCount, 0);
      expect(sessionExpiredCalled, isTrue);
      expect(await store.read(), isNull);
    });

    test(
      'prevents infinite retry loop with hasRetriedAfterRefresh guard',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'expired-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        // Every response returns 401 with tokenExpired
        final mainAdapter = _MockAdapter();
        for (var i = 0; i < 10; i++) {
          mainAdapter.enqueueError(
            statusCode: 401,
            data: _tokenExpiredBody,
            statusMessage: 'Unauthorized',
          );
        }

        final refreshAdapter = _MockAdapter()..enqueueRefreshSuccess();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected
        }

        // Should be: 1 original + 1 retry = 2 calls to mainAdapter
        // (plus 1 refresh call)
        expect(mainAdapter.callCount, lessThanOrEqualTo(2));
        expect(refreshAdapter.callCount, 1);
      },
    );

    test(
      'clears session and calls onSessionExpired when refresh response is not success',
      () async {
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'expired-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: _tokenExpiredBody,
            statusMessage: 'Unauthorized',
          );

        // Refresh endpoint returns error
        final refreshAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: {
              'type':
                  'https://api.lumos.example/problems/auth/refresh-token-invalid',
              'title': 'Refresh token invalid',
              'detail': 'The refresh token is invalid.',
              'code': 'AUTH_REFRESH_TOKEN_INVALID',
            },
            statusMessage: 'Unauthorized',
          );

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.get('/api/v1/test');
        } on DioException {
          // Expected
        }

        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );

    test('onSessionExpired setter wires callback after construction', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: '',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );

      final interceptor = AuthInterceptor(
        dio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
          ..httpClientAdapter = mainAdapter,
        sessionStore: store,
        refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000')),
      );
      interceptor.onSessionExpired = () async {
        sessionExpiredCalled = true;
      };

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(interceptor);

      try {
        await dio.get('/api/v1/test');
      } on DioException {
        // Expected
      }

      expect(sessionExpiredCalled, isTrue);
      expect(await store.read(), isNull);
    });

    test('deduplicates concurrent refresh requests', () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        )
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        )
        ..enqueueSuccess()
        ..enqueueSuccess();

      final refreshAdapter = _MockAdapter()..enqueueRefreshSuccess();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
        ),
      );

      // Fire two concurrent requests — both get 401
      // The refresh should only happen once
      try {
        await Future.wait([dio.get('/api/v1/test'), dio.get('/api/v1/other')]);
      } on DioException {
        // Expected when refresh/retry fails
      }

      // Only one refresh call should have been made
      expect(refreshAdapter.callCount, 1);
    });

    test('refreshes on a streamed 401 whose Problem Details body is not '
        'decodable (ResponseType.stream)', () async {
      // SSE requests use ResponseType.stream: the Dio transformer keeps
      // ResponseBody (the raw stream) as `response.data` for both 2xx and
      // error responses, so the body is never JSON-decoded into a Map. The
      // mapper would throw FormatException, and the refresh decision must
      // fall back to status-code + content-type detection instead of
      // force-clearing the session.
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'valid-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        )
        ..enqueueSuccess(
          data: <String, Object?>{'event': 'done', 'data': <String, Object?>{}},
        );

      final refreshAdapter = _MockAdapter()..enqueueRefreshSuccess();

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = refreshAdapter,
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      final response = await dio.post<ResponseBody>(
        '/api/v1/user/assistant/messages/stream',
        data: const <String, Object?>{'messages': <Object?>[]},
        options: Options(responseType: ResponseType.stream),
      );

      // Original streamed request 401 → refresh → retry succeeded.
      expect(mainAdapter.callCount, 2);
      expect(refreshAdapter.callCount, 1);
      expect(response.statusCode, 200);
      expect(sessionExpiredCalled, isFalse);

      // Retry request uses the fresh access token.
      final retryRequest = mainAdapter.capturedRequests[1];
      expect(retryRequest.headers['Authorization'], 'Bearer new-access-token');
      expect(retryRequest.extra['hasRetriedAfterRefresh'], true);
      expect(retryRequest.responseType, ResponseType.stream);
    });

    test(
      'clears session on a streamed 401 without a problem+json content type',
      () async {
        // A streamed 401 whose content-type is not application/problem+json
        // (e.g. an intervening proxy / gateway) is not a refresh candidate —
        // the plain 401 path clears the session.
        final store = _MemorySessionStore();
        await store.write(
          const LucentSessionTokens(
            accessToken: 'expired-token',
            refreshToken: 'valid-refresh-token',
          ),
        );

        bool sessionExpiredCalled = false;
        final mainAdapter = _MockAdapter()
          ..enqueueError(
            statusCode: 401,
            data: 'Unauthorized',
            statusMessage: 'Unauthorized',
            contentType: 'text/plain',
          );

        final refreshAdapter = _MockAdapter();

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
        dio.httpClientAdapter = mainAdapter;
        dio.interceptors.add(
          AuthInterceptor(
            dio: dio,
            sessionStore: store,
            refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
              ..httpClientAdapter = refreshAdapter,
            onSessionExpired: () async {
              sessionExpiredCalled = true;
            },
          ),
        );

        try {
          await dio.post<ResponseBody>(
            '/api/v1/user/assistant/messages/stream',
            data: const <String, Object?>{'messages': <Object?>[]},
            options: Options(responseType: ResponseType.stream),
          );
          fail('expected the 401 to surface as a DioException');
        } on DioException {
          // Expected.
        }

        expect(mainAdapter.callCount, 1);
        expect(refreshAdapter.callCount, 0);
        expect(sessionExpiredCalled, isTrue);
        expect(await store.read(), isNull);
      },
    );
  });

  test(
    'a stale 401 from a pre-login request does not clear a newer session',
    () async {
      final store = _MemorySessionStore();
      await store.write(
        const LucentSessionTokens(
          accessToken: 'old-access-token',
          refreshToken: 'old-refresh-token',
        ),
      );

      bool sessionExpiredCalled = false;
      final mainAdapter = _GatedMockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
      dio.httpClientAdapter = mainAdapter;
      dio.interceptors.add(
        AuthInterceptor(
          dio: dio,
          sessionStore: store,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
            ..httpClientAdapter = _MockAdapter(),
          onSessionExpired: () async {
            sessionExpiredCalled = true;
          },
        ),
      );

      final pending = dio.get('/api/v1/test');
      await mainAdapter.started.future;
      // The user logs in again while the old request is still in flight.
      await store.write(
        const LucentSessionTokens(
          accessToken: 'fresh-access-token',
          refreshToken: 'fresh-refresh-token',
        ),
      );
      mainAdapter.release();

      await expectLater(pending, throwsA(isA<DioException>()));
      expect(sessionExpiredCalled, isFalse);
      expect((await store.read())?.accessToken, 'fresh-access-token');
    },
  );

  group('AuthInterceptor.refreshSession — shared coalesced refresh', () {
    late _SingleUseRefreshAdapter refreshAdapter;
    late _MemorySessionStore store;
    late Dio dio;
    late AuthInterceptor interceptor;

    setUp(() {
      refreshAdapter = _SingleUseRefreshAdapter();
      store = _MemorySessionStore();
      final mainAdapter = _MockAdapter()
        ..enqueueError(
          statusCode: 401,
          data: _tokenExpiredBody,
          statusMessage: 'Unauthorized',
        )
        ..enqueueSuccess(data: <String, dynamic>{});
      dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
        ..httpClientAdapter = mainAdapter;
      interceptor = AuthInterceptor(
        dio: dio,
        sessionStore: store,
        refreshDio: Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
          ..httpClientAdapter = refreshAdapter,
      );
      dio.interceptors.add(interceptor);
    });

    tearDown(() => dio.close(force: true));

    test('an explicit refresh concurrent with the 401 refresh spends the '
        'single-use refresh token only once', () async {
      // Backend semantics: the refresh token is single-use — the session row
      // is claimed by an atomic delete, so whichever refresh arrives second
      // is rejected with AUTH_REFRESH_TOKEN_INVALID. On the 401 path that
      // used to wipe the session of a user whose session was still valid.
      await store.write(
        const LucentSessionTokens(
          accessToken: 'expired-token',
          refreshToken: 'rt-1',
        ),
      );

      // Request A: the access token is expired, so the interceptor refreshes
      // automatically and retries.
      final authGuardedGet = dio.get<void>(
        '/api/v1/account',
        options: Options(extra: const <String, Object?>{}),
      );
      // Wait until A's refresh call is actually in flight, then issue the
      // concurrent explicit refresh (the session restore flow would do this
      // while a background 401 refresh is still running).
      await refreshAdapter.waitForCall();
      final explicitRefresh = interceptor.refreshSession();

      final results = await Future.wait(<Future<Object?>>[
        authGuardedGet,
        explicitRefresh,
      ]);
      final accountResponse = results[0]! as Response<void>;
      final refreshed = results[1]! as LucentSessionTokens;

      expect(refreshAdapter.claimedTokens, <String>[
        'rt-1',
      ], reason: 'the single-use refresh token must never be spent twice');
      expect(refreshAdapter.callCount, 1);
      expect(accountResponse.statusCode, 200);

      // Both callers observe the same rotated token pair.
      expect(refreshed.refreshToken, 'rt-2');
      expect((await store.read())?.refreshToken, 'rt-2');
    });
  });
}
