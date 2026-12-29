import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/widgets/shared/oauth_callback_parser.dart';

/// A deep link resolved to a concrete provider callback.
class OAuthDeepLink {
  const OAuthDeepLink({
    required this.provider,
    required this.code,
    required this.state,
    this.returnTo,
  });

  final OAuthProviderId provider;
  final String code;
  final String state;

  /// Optional post-login target carried by the callback link.
  final String? returnTo;
}

/// Resolves an incoming deep-link [uri] into an [OAuthDeepLink].
///
/// Accepts the same callback shapes as [OAuthCallbackParser]:
/// - `https://<host>/login/oauth/{logto|pocket-id}?code=..&state=..`
/// - `luminous://login/oauth/{logto|pocket-id}?code=..&state=..`
/// - `luminous:///login/oauth/{logto|pocket-id}?code=..&state=..`
///
/// Returns `null` when the path is not a supported OIDC callback or `code` is
/// missing.
OAuthDeepLink? parseOAuthDeepLink(Uri uri, {String? fallbackState}) {
  final provider = _providerForPath(_callbackPath(uri));
  if (provider == null) return null;

  final callback = OAuthCallbackParser.parse(uri.toString(), fallbackState);
  if (callback == null) return null;

  final returnTo = uri.queryParameters['returnTo']?.trim();

  return OAuthDeepLink(
    provider: provider,
    code: callback.code,
    state: callback.state,
    returnTo: (returnTo?.isEmpty ?? true) ? null : returnTo,
  );
}

/// The callback path carried by [uri], tolerant of how custom schemes parse.
String _callbackPath(Uri uri) {
  final path = uri.path;
  if (uri.host.isEmpty) return path;
  if (uri.scheme == 'http' || uri.scheme == 'https') return path;
  return '/${uri.host}$path';
}

OAuthProviderId? _providerForPath(String path) {
  final normalized = path.endsWith('/') && path.length > 1
      ? path.substring(0, path.length - 1)
      : path;
  for (final provider in OAuthProviderId.values) {
    if (provider.callbackPath == normalized) return provider;
  }
  return null;
}
