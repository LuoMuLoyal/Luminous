import 'package:luminous/features/auth/data/datasources/oauth_callback_types.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';

/// Stub used on Web, where OAuth callbacks arrive as route query parameters.
class OAuthLoopbackCallbackListener {
  const OAuthLoopbackCallbackListener();

  bool get isSupported => false;

  Future<OAuthCallbackServer> start(OAuthProviderId provider) {
    throw UnsupportedError('Loopback OAuth callback is not supported on Web.');
  }
}
