import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/data/externals.dart';

/// KV-backed store for locally installed external plugin packages.
final externalPluginStoreProvider = Provider<ExternalPluginStore>((ref) {
  return ExternalPluginStore(KvStore.tryInstance ?? MemoryKvStore());
}, name: 'externalPluginStore');
