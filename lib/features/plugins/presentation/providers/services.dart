import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';

final pluginAssetLoaderProvider = Provider<PluginAssetLoader>(
  (ref) => const PluginAssetLoader(),
  name: 'pluginAssetLoader',
);

final pluginSettingsStoreProvider = Provider<PluginSettingsStore>(
  (ref) => PluginSettingsStore(ref.watch(kvStoreProvider)),
  name: 'pluginSettingsStore',
);

class PluginSettingsRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final pluginSettingsRevisionProvider =
    NotifierProvider<PluginSettingsRevision, int>(PluginSettingsRevision.new);
