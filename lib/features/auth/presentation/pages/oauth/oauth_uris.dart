import 'package:flutter/foundation.dart';
import 'package:luminous/core/router/deep_link.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/oauth/oauth_navigation.dart';

/// Builds the OAuth callback URI for native deep-link return.
///
/// The backend validates `callbackUri` as a loopback `http` address, an
/// `https` URL whose origin is in `CORS_ORIGIN` and whose path matches the
/// provider callback path, or a whitelisted custom URL scheme path.
///
/// Prefers the verified https App Link / Universal Link when
/// `LUMINOUS_DEEP_LINK_HOST` is configured, then the custom scheme fallback
/// (`LUMINOUS_DEEP_LINK_SCHEME`). Returns `null` when neither is configured,
/// in which case callers bind the loopback callback server instead.
///
/// Private-use URI schemes follow RFC 8252 §7.1: a single slash after the
/// scheme (e.g. `com.example.app:/login/oauth/logto`) because there is no
/// naming authority for the scheme.
String? nativeOAuthCallbackUri(
  OAuthProviderId provider, {
  String? returnTo,
  String? host,
  String? scheme,
}) {
  final resolvedHost = host ?? deepLinkHostValue;
  final rt = safeReturnTo(returnTo);
  if (resolvedHost.isNotEmpty) {
    return Uri(
      scheme: 'https',
      host: resolvedHost,
      path: provider.callbackPath,
      queryParameters: rt == null ? null : {'returnTo': rt},
    ).toString();
  }

  final resolvedScheme = scheme ?? deepLinkSchemeValue;
  if (resolvedScheme.isNotEmpty) {
    return Uri(
      scheme: resolvedScheme,
      path: provider.callbackPath,
      queryParameters: rt == null ? null : {'returnTo': rt},
    ).toString();
  }

  return null;
}

/// Builds the OAuth callback URI for web platforms (same-origin route).
String? webOAuthCallbackUri(OAuthProviderId provider, {String? returnTo}) {
  if (!kIsWeb) return null;
  final base = Uri.base;
  final rt = safeReturnTo(returnTo);
  return Uri(
    scheme: base.scheme,
    host: base.host,
    port: base.hasPort ? base.port : null,
    path: provider.callbackPath,
    queryParameters: rt == null ? null : {'returnTo': rt},
  ).toString();
}
