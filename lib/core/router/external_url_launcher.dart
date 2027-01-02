import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'external_url_launcher.g.dart';

/// Opens URLs in the platform browser or an in-app auth session.
class ExternalUrlLauncher {
  const ExternalUrlLauncher();

  static const MethodChannel _authSessionChannel = MethodChannel(
    'com.devluo.luminous/auth_session',
  );

  Future<bool> open(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Opens a URL in a browser tab hosted by the system.
  ///
  /// Android maps this to Chrome Custom Tabs (or the browser's fallback);
  /// desktop keeps the external browser because callbacks use loopback.
  Future<bool> openInAppBrowser(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }

  /// Opens an OAuth authorize URL.
  ///
  /// Web navigates the current tab so the same-origin callback route replaces
  /// the login page. Android opens Chrome Custom Tabs so the callback returns
  /// through the registered App Link / custom scheme. iOS callers use
  /// [authenticateOAuth] so ASWebAuthenticationSession returns the callback
  /// URL directly. Desktop opens the external browser.
  Future<bool> openOAuthAuthorize(Uri uri) {
    if (kIsWeb) {
      return launchUrl(uri, webOnlyWindowName: '_self');
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _openAndroidOAuth(uri);
    }
    return open(uri);
  }

  Future<bool> _openAndroidOAuth(Uri uri) async {
    final opened = await openInAppBrowser(uri);
    if (opened) return true;
    return open(uri);
  }

  /// Runs ASWebAuthenticationSession on iOS and resolves with the callback URL.
  ///
  /// Returns `null` when the user cancels. [callbackUri] supplies the callback
  /// scheme (or HTTPS host/path for a Universal Link) that Lucent registered
  /// for this provider.
  Future<Uri?> authenticateOAuth(Uri uri, {required Uri callbackUri}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      throw UnsupportedError(
        'ASWebAuthenticationSession is only available on iOS.',
      );
    }
    final isHttps = callbackUri.scheme == 'https';
    final result = await _authSessionChannel
        .invokeMethod<String>('authenticate', <String, Object?>{
          'url': uri.toString(),
          'callbackScheme': isHttps ? 'https' : callbackUri.scheme,
          if (isHttps) 'httpsHost': callbackUri.host,
          if (isHttps) 'httpsPath': callbackUri.path,
        });
    if (result == null || result.isEmpty) return null;
    return Uri.tryParse(result);
  }
}

@riverpod
ExternalUrlLauncher externalUrlLauncher(Ref ref) {
  return const ExternalUrlLauncher();
}
