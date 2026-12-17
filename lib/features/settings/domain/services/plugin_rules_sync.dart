import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';

/// One `contributes.rules[]` pack resolved from a plugin asset.
class PluginRulesContribution {
  const PluginRulesContribution({
    required this.pluginId,
    required this.packId,
    required this.ruleIds,
  });

  final String pluginId;
  final String packId;
  final List<String> ruleIds;
}

/// Loads rule packs declared under a plugin's `contributes.rules`.
///
/// Hosting of rule *execution* stays on Lucent; the client only validates that
/// the pack assets parse so enable/disable can sync install state.
Future<List<PluginRulesContribution>> loadPluginRulesContributions({
  required String pluginId,
  required String pluginRootPath,
  AssetBundle? bundle,
}) async {
  final assets = bundle ?? rootBundle;
  final root = _normalizeRoot(pluginRootPath);
  final manifestJson =
      jsonDecode(await assets.loadString('$root/plugin.json'))
          as Map<String, dynamic>;
  final contributes = manifestJson['contributes'] as Map<String, dynamic>?;
  final rules = contributes?['rules'] as List<dynamic>? ?? const [];
  if (rules.isEmpty) return const [];

  final out = <PluginRulesContribution>[];
  for (final raw in rules) {
    final path = (raw as Map<String, dynamic>)['path'] as String;
    final packJson =
        jsonDecode(await assets.loadString('$root/$path'))
            as Map<String, dynamic>;
    final packId = packJson['id'] as String? ?? path;
    final ruleIds = (packJson['ruleIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(growable: false);
    out.add(
      PluginRulesContribution(
        pluginId: pluginId,
        packId: packId,
        ruleIds: ruleIds,
      ),
    );
  }
  return out;
}

/// Confirms rule-pack assets load when the plugin is enabled.
///
/// Lucent suggestion pipeline gates the listed `ruleIds` from install state;
/// the client only validates the pack is readable (and no-ops on failure).
Future<void> syncPluginRulesContributions({
  required PluginDirectoryItem directory,
  required bool enabled,
  AssetBundle? bundle,
}) async {
  if (!enabled) return;
  try {
    await loadPluginRulesContributions(
      pluginId: directory.id,
      pluginRootPath: directory.path,
      bundle: bundle,
    );
  } on Object {
    return;
  }
}

String _normalizeRoot(String path) {
  if (path.endsWith('/')) return path.substring(0, path.length - 1);
  return path;
}
