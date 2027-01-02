import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/auth/data/datasources/auth.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'repository.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final dioClient = ref.watch(lucentDioClientProvider);
  return LucentAuthRepository(
    ref.watch(lucentClientProvider),
    ref.watch(lucentSessionStoreProvider),
    dioClient.refreshSession,
  );
}
