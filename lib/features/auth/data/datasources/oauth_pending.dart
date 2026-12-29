import 'dart:convert';

import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';

/// The external login this client started and is waiting to complete.
///
/// Persisted before opening the browser so a Web same-tab redirect (which
/// reloads the Dart state) can still verify the returned `state`. It is not a
/// credential: the value is already carried in the authorization URL.
class OAuthPendingLogin {
  const OAuthPendingLogin({required this.provider, required this.state});

  final OAuthProviderId provider;
  final String state;

  Map<String, Object?> toJson() => {
    'provider': provider.wireValue,
    'state': state,
  };

  static OAuthPendingLogin? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final providerValue = raw['provider'];
    final stateValue = raw['state'];
    if (providerValue is! String ||
        stateValue is! String ||
        stateValue.isEmpty) {
      return null;
    }
    final provider = oauthProviderIdFromWire(providerValue);
    if (provider == null) return null;
    return OAuthPendingLogin(provider: provider, state: stateValue);
  }
}

/// Persists the one in-flight external login for callback verification.
class OAuthPendingStore {
  const OAuthPendingStore(this._store);

  static const String storageKey = 'auth.oauth.pending';

  final KvStore _store;

  Future<void> save(OAuthPendingLogin pending) {
    return _store.set(storageKey, jsonEncode(pending.toJson()));
  }

  OAuthPendingLogin? read() {
    final raw = _store.getOrNull<String>(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return OAuthPendingLogin.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() => _store.remove(storageKey);
}
