import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:luminous/features/auth/data/datasources/oauth_callback_types.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';

/// Binds an ephemeral loopback HTTP server to receive one OAuth callback.
///
/// RFC 8252 §7.3 recommends loopback redirection for desktop apps, where the
/// client can listen on `127.0.0.1` without special permissions; mobile apps
/// use claimed https links or a private-use URI scheme instead. The browser
/// redirects to `http://127.0.0.1:<port>/login/oauth/<provider>` with `code`
/// and `state`, and Lucent accepts loopback `http` callback URIs with a port.
class OAuthLoopbackCallbackListener {
  const OAuthLoopbackCallbackListener();

  bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  Future<OAuthCallbackServer> start(OAuthProviderId provider) async {
    if (!isSupported) {
      throw UnsupportedError(
        'Loopback OAuth callback is only supported on desktop platforms.',
      );
    }
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final completer = Completer<OAuthCallbackPayload>();
    late final StreamSubscription<HttpRequest> subscription;
    var closed = false;

    subscription = server.listen((request) async {
      final code = request.uri.queryParameters['code']?.trim();
      final state = request.uri.queryParameters['state']?.trim();
      final isCallbackPath = request.uri.path == provider.callbackPath;
      if (isCallbackPath &&
          code != null &&
          code.isNotEmpty &&
          state != null &&
          state.isNotEmpty &&
          !completer.isCompleted) {
        completer.complete(OAuthCallbackPayload(code: code, state: state));
        await _respond(
          request.response,
          statusCode: HttpStatus.ok,
          body: _okHtml,
        );
        return;
      }

      await _respond(
        request.response,
        statusCode: HttpStatus.badRequest,
        body: _badRequestHtml,
      );
    });

    return OAuthCallbackServer(
      callbackUri: Uri(
        scheme: 'http',
        host: InternetAddress.loopbackIPv4.address,
        port: server.port,
        path: provider.callbackPath,
      ),
      callback: completer.future,
      close: () async {
        if (closed) return;
        closed = true;
        await subscription.cancel();
        await server.close(force: true);
      },
    );
  }

  Future<void> _respond(
    HttpResponse response, {
    required int statusCode,
    required String body,
  }) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.html;
    response.write(body);
    await response.close();
  }

  static const _okHtml = '''
<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<title>Luminous</title>
<body style="font-family: system-ui, sans-serif; padding: 48px; text-align: center;">
<p>登录完成，可以关闭此页面并返回应用。</p>
<p>Sign-in complete. You can close this page and return to the app.</p>
</body>
</html>
''';

  static const _badRequestHtml = '''
<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<title>Luminous</title>
<body style="font-family: system-ui, sans-serif; padding: 48px; text-align: center;">
<p>登录回调无效，请返回应用重试。</p>
<p>Invalid sign-in callback. Return to the app and try again.</p>
</body>
</html>
''';
}
