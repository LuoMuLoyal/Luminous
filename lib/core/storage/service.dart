import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/core/storage/kv_store.dart';

/// Typed capability token for the local key-value storage service.
const PluginServiceToken<KvStore> kvStoreToken = PluginServiceToken<KvStore>(
  'storage.kv',
);

/// Storage service implementation that resolves the opened Hive store lazily.
///
/// Activation does not require the box to be opened yet (tests and startup can
/// install the plugin before bootstrap opens storage); each operation delegates
/// to [KvStore.instance] at call time.
class DeferredKvStoreService implements KvStore {
  const DeferredKvStoreService();

  KvStore get _delegate => KvStore.instance;

  @override
  T get<T>(String key, {required T fallback}) =>
      _delegate.get<T>(key, fallback: fallback);

  @override
  T? getOrNull<T>(String key) => _delegate.getOrNull<T>(key);

  @override
  Future<void> set(String key, Object? value) => _delegate.set(key, value);

  @override
  Future<void> remove(String key) => _delegate.remove(key);

  @override
  bool containsKey(String key) => _delegate.containsKey(key);

  @override
  Future<void> clear() => _delegate.clear();

  @override
  Map<String, Object?> snapshot() => _delegate.snapshot();
}

/// Core preference store seam. Defaults to the process-wide KV store; the app
/// composition root overrides it with the active plugin storage service.
final kvStoreServiceProvider = Provider<KvStore>(
  (ref) => KvStore.instance,
  name: 'kvStoreService',
);
