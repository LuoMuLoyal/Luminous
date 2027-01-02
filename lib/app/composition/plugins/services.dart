import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/data/plugin_assets.dart';
import 'package:luminous/features/plugins/data/plugin_settings_store.dart';

final pluginAssetLoaderProvider = Provider<PluginAssetLoader>(
  (ref) => const PluginAssetLoader(),
  name: 'pluginAssetLoader',
);

final pluginSettingsStoreProvider = Provider<PluginSettingsStore>(
  (ref) => PluginSettingsStore(KvStore.instance),
  name: 'pluginSettingsStore',
);

class PluginSettingsRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final pluginSettingsRevisionProvider =
    NotifierProvider<PluginSettingsRevision, int>(PluginSettingsRevision.new);
