/// Payload received on the loopback OAuth callback server.
class OAuthCallbackPayload {
  const OAuthCallbackPayload({required this.code, required this.state});

  final String code;
  final String state;
}

/// A bound loopback HTTP server waiting for one OAuth callback.
class OAuthCallbackServer {
  const OAuthCallbackServer({
    required this.callbackUri,
    required this.callback,
    required this.close,
  });

  /// Loopback `http://127.0.0.1:<port>/login/oauth/<provider>` callback URI.
  final Uri callbackUri;

  /// Resolves when the browser redirects back with `code` and `state`.
  final Future<OAuthCallbackPayload> callback;

  /// Stops listening and releases the loopback port.
  final Future<void> Function() close;
}
