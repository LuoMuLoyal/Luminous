import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/auth/data/datasources/auth.dart';
import 'package:luminous/features/auth/data/datasources/oauth_callback_listener.dart';
import 'package:luminous/features/auth/data/datasources/oauth_pending.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final dioClient = ref.watch(lucentDioClientProvider);
  return LucentAuthRepository(
    ref.watch(lucentClientProvider),
    ref.watch(lucentSessionStoreProvider),
    // Route the explicit session-restore refresh through the interceptor's
    // coalesced refresh so it can never race the automatic 401 refresh for the
    // same single-use refresh token.
    dioClient.refreshSession,
  );
}

@riverpod
OAuthLoopbackCallbackListener oauthLoopbackCallbackListener(Ref ref) {
  return const OAuthLoopbackCallbackListener();
}

@riverpod
OAuthPendingStore oauthPendingStore(Ref ref) {
  return OAuthPendingStore(ref.watch(kvStoreProvider));
}
