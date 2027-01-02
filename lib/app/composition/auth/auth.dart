import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/features/auth/data/datasources/oauth_callback_listener.dart';
import 'package:luminous/features/auth/data/datasources/oauth_pending.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:luminous/app/composition/auth/repository.dart'
    show authRepositoryProvider;

part 'auth.g.dart';

@riverpod
OAuthLoopbackCallbackListener oauthLoopbackCallbackListener(Ref ref) {
  return const OAuthLoopbackCallbackListener();
}

@riverpod
OAuthPendingStore oauthPendingStore(Ref ref) {
  return OAuthPendingStore(ref.watch(kvStoreProvider));
}
