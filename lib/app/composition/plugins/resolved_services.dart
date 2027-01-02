import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';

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
