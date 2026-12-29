import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/auth/data/datasources/oauth_callback_listener.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';

Future<int> _getStatus(Uri uri) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode;
  } finally {
    client.close(force: true);
  }
}

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('binds loopback callback and resolves code/state', () async {
    const listener = OAuthLoopbackCallbackListener();
    final server = await listener.start(OAuthProviderId.logto);
    addTearDown(server.close);

    expect(server.callbackUri.host, '127.0.0.1');
    expect(server.callbackUri.port, greaterThan(0));
    expect(server.callbackUri.path, '/login/oauth/logto');

    final callbackFuture = server.callback;
    final status = await _getStatus(
      server.callbackUri.replace(
        queryParameters: {'code': ' c1 ', 'state': ' s1 '},
      ),
    );
    expect(status, HttpStatus.ok);

    final payload = await callbackFuture;
    expect(payload.code, 'c1');
    expect(payload.state, 's1');
  });

  test('rejects a callback on the wrong provider path', () async {
    const listener = OAuthLoopbackCallbackListener();
    final server = await listener.start(OAuthProviderId.pocketId);
    addTearDown(server.close);

    final status = await _getStatus(
      server.callbackUri.replace(
        path: '/login/oauth/logto',
        queryParameters: {'code': 'c1', 'state': 's1'},
      ),
    );
    expect(status, HttpStatus.badRequest);
    expect(server.callbackUri.path, '/login/oauth/pocket-id');
  });
  test('is disabled on mobile platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    });
    const listener = OAuthLoopbackCallbackListener();

    expect(listener.isSupported, isFalse);
    await expectLater(
      listener.start(OAuthProviderId.logto),
      throwsUnsupportedError,
    );
  });
}
