import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:luminous/app/auth_session_adapter.dart'
    show FeatureAuthSessionGateway;
import 'package:luminous/app/composition/auth/repository.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/safety/data/repositories/check.dart';
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/safety/presentation/providers/services.dart';

/// Resolved local key-value storage capability from the active plugin runtime.
final kvStoreProvider = Provider<KvStore>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresStoragePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.storageCore,
  );
  if (!declaresStoragePlugin) {
    // Legacy catalogs and isolated component tests predate storage-core.
    return KvStore.instance;
  }
  final service = pluginServiceOrNull(ref, kvStoreToken);
  if (service == null) {
    throw StateError('No active plugin provides the storage.kv service');
  }
  return service;
}, name: 'kvStore');

/// Resolved session token store from the active plugin runtime.
final resolvedSessionStoreProvider = Provider<LucentSessionStore>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresAuthPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.authCore,
  );
  if (!declaresAuthPlugin) {
    return const SecureLucentSessionStore();
  }
  final service = pluginServiceOrNull(ref, sessionStoreToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the auth.session_store service',
    );
  }
  return service;
}, name: 'resolvedSessionStore');

/// Resolved account/session gateway from the active plugin runtime.
final resolvedAuthGatewayProvider = Provider<AuthSessionGateway>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresAuthPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.authCore,
  );
  if (!declaresAuthPlugin) {
    return FeatureAuthSessionGateway(ref.watch(authRepositoryProvider));
  }
  final service = pluginServiceOrNull(ref, authGatewayToken);
  if (service == null) {
    throw StateError('No active plugin provides the auth.gateway service');
  }
  return service;
}, name: 'resolvedAuthGateway');

/// Resolved offline sync worker from the active plugin runtime.
final resolvedSyncWorkerProvider = Provider<SyncWorker>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresSyncPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.syncCore,
  );
  if (!declaresSyncPlugin) {
    final worker = createHostSyncWorker(ref);
    startSyncWorker(worker);
    ref.onDispose(worker.stop);
    return worker;
  }
  final service = pluginServiceOrNull(ref, syncWorkerToken);
  if (service == null) {
    throw StateError('No active plugin provides the sync.worker service');
  }
  return service;
}, name: 'resolvedSyncWorker');

/// Resolved medication risk-check engine repository from the plugin runtime.
final resolvedSafetyRiskRepositoryProvider =
    Provider<MedicineRiskCheckRepository>((ref) {
      final service = pluginServiceOrNull(ref, safetyRiskRepositoryToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the safety.risk_repository service',
        );
      }
      return service;
    }, name: 'resolvedSafetyRiskRepository');

/// Binds core auth/session seams to plugin-provided services in the app root.
List<Override> pluginServiceProviderOverrides() => [
  lucentSessionStoreProvider.overrideWith(
    (ref) => ref.watch(resolvedSessionStoreProvider),
  ),
  authSessionGatewayProvider.overrideWith(
    (ref) => ref.watch(resolvedAuthGatewayProvider),
  ),
  syncWorkerProvider.overrideWith(
    (ref) => ref.watch(resolvedSyncWorkerProvider),
  ),
  medicineRiskCheckRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedSafetyRiskRepositoryProvider),
  ),
];
