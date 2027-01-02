import 'package:luminous/features/plugins/domain/entities/composition.dart';

/// Result of applying a profile's ordered bundle and patch layers.
class PluginCompositionResolution {
  const PluginCompositionResolution({
    required this.enabledByPlugin,
    required this.layers,
    required this.errors,
  });

  /// Effective plugin enable flags after all layers; absent plugins are off.
  final Map<String, bool> enabledByPlugin;

  /// Layer trace in application order (`bundle:<id>` / `patch:<pluginId>`).
  final List<String> layers;

  /// Non-fatal composition errors (unknown bundle ids etc.).
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

/// Resolves a profile over an empty plugin row list by stacking bundles in
/// order, then applying profile patches. Later layers override earlier ones;
/// [PluginProfilePatch.remove] deletes a row; a patch without [enabled] mounts
/// the plugin enabled.
PluginCompositionResolution resolvePluginComposition({
  required PluginProfile profile,
  required Map<String, PluginBundle> bundles,
}) {
  final enabled = <String, bool>{};
  final layers = <String>[];
  final errors = <String>[];

  for (final bundleId in profile.bundles) {
    final bundle = bundles[bundleId];
    if (bundle == null) {
      errors.add('unknown bundle: $bundleId');
      continue;
    }
    layers.add('bundle:$bundleId');
    for (final entry in bundle.entries) {
      enabled[entry.pluginId] = entry.enabled;
    }
  }

  for (final patch in profile.patches) {
    layers.add('patch:${patch.pluginId}');
    if (patch.remove) {
      enabled.remove(patch.pluginId);
      continue;
    }
    enabled[patch.pluginId] = patch.enabled ?? true;
  }

  return PluginCompositionResolution(
    enabledByPlugin: Map<String, bool>.unmodifiable(enabled),
    layers: List<String>.unmodifiable(layers),
    errors: List<String>.unmodifiable(errors),
  );
}
