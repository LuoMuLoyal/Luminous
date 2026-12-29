/// External OIDC login provider supported by Lucent.
enum OAuthProviderId {
  logto('logto', '/login/oauth/logto'),
  pocketId('pocket-id', '/login/oauth/pocket-id');

  const OAuthProviderId(this.wireValue, this.callbackPath);

  /// Wire identifier accepted by Lucent (`logto` / `pocket-id`).
  final String wireValue;

  /// Fixed client callback path shared by backend allowlist and deep links.
  final String callbackPath;
}

/// Login category advertised by `GET /auth/providers`.
enum AuthProviderKind { oauth, passkey }

class AuthProvider {
  const AuthProvider({required this.id, required this.kind});

  final OAuthProviderId id;
  final AuthProviderKind kind;
}

/// Backend provider ids outside the two supported values are ignored.
OAuthProviderId? oauthProviderIdFromWire(String value) {
  for (final id in OAuthProviderId.values) {
    if (id.wireValue == value) return id;
  }
  return null;
}
