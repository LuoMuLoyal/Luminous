import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/data/bundled_composition.dart';
import 'package:luminous/features/plugins/domain/entities/composition.dart';
import 'package:luminous/features/plugins/domain/services/plugin_composition.dart';

/// Bundles available to the active composition (overridable for tests).
final pluginBundlesProvider = Provider<Map<String, PluginBundle>>(
  (ref) => BundledPluginComposition.bundlesById,
  name: 'pluginBundles',
);

/// Profiles available to the active composition (overridable for tests).
final pluginProfilesProvider = Provider<Map<String, PluginProfile>>(
  (ref) => BundledPluginComposition.profilesById,
  name: 'pluginProfiles',
);

/// Persisted selected profile id. Reads through the process-wide KV store
/// because composition must resolve before the plugin runtime itself exists.
class PluginProfileSelection extends Notifier<String> {
  @override
  String build() {
    final store = KvStore.tryInstance;
    return store?.getOrNull<String>(PrefKeys.pluginProfileId) ?? 'default';
  }

  Future<void> select(String profileId) async {
    if (state == profileId) return;
    state = profileId;
    final store = KvStore.tryInstance;
    if (store != null) {
      await store.set(PrefKeys.pluginProfileId, profileId);
    }
  }
}

final pluginProfileSelectionProvider =
    NotifierProvider<PluginProfileSelection, String>(
      PluginProfileSelection.new,
      name: 'pluginProfileSelection',
    );

final pluginProfileProvider = Provider<PluginProfile>((ref) {
  final id = ref.watch(pluginProfileSelectionProvider);
  final profiles = ref.watch(pluginProfilesProvider);
  return profiles[id] ??
      profiles['default'] ??
      const PluginProfile(
        schemaVersion: 1,
        id: 'default',
        name: {'en-US': 'Default'},
      );
}, name: 'pluginProfile');

final pluginCompositionProvider = Provider<PluginCompositionResolution>((ref) {
  return resolvePluginComposition(
    profile: ref.watch(pluginProfileProvider),
    bundles: ref.watch(pluginBundlesProvider),
  );
}, name: 'pluginComposition');
