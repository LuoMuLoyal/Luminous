import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';

/// Typed capability token for the host's executable plugin loader boundary.
const PluginServiceToken<ExecutablePluginLoader> executablePluginLoaderToken =
    PluginServiceToken<ExecutablePluginLoader>('plugins.executable_loader');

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

/// Loader used by the external plugin lifecycle to start isolated runtimes.
final pluginExecutableLoaderProvider = Provider<ExecutablePluginLoader>(
  (ref) => ref.watch(resolvedExecutablePluginLoaderProvider),
  name: 'pluginExecutableLoader',
);

/// Ed25519 trust store configured through `LUMINOUS_PLUGIN_TRUST_KEYS`.
///
/// Format: comma-separated `keyId:base64PublicKey` entries. Empty by default,
/// which makes executable package verification fail closed.
final pluginSignatureVerifierProvider = Provider<PluginSignatureVerifier>(
  (ref) => PluginSignatureVerifier.fromCompactString(
    const String.fromEnvironment('LUMINOUS_PLUGIN_TRUST_KEYS'),
  ),
  name: 'pluginSignatureVerifier',
);
