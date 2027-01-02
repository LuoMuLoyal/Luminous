import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// One `contributes.rules[]` pack resolved from a plugin.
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

/// Loads rule packs declared in [directory]'s resolved contributions.
///
/// Hosting of rule *execution* stays on Lucent; the client only validates that
/// the pack assets parse so enable/disable can sync install state.
Future<List<PluginRulesContribution>> loadPluginRulesContributions({
  required PluginDirectoryItem directory,
  AssetBundle? bundle,
}) async {
  final assets = bundle ?? rootBundle;
  final root = _normalizeRoot(directory.path);
  final rules = directory.contributions.rules;
  if (rules.isEmpty) return const [];

  final out = <PluginRulesContribution>[];
  for (final rule in rules) {
    if (rule.ruleIds.isNotEmpty) {
      out.add(
        PluginRulesContribution(
          pluginId: directory.id,
          packId: rule.id ?? rule.path ?? '',
          ruleIds: rule.ruleIds,
        ),
      );
      continue;
    }
    final path = rule.path;
    if (path == null || path.isEmpty) continue;
    final packJson =
        jsonDecode(await assets.loadString('$root/$path'))
            as Map<String, dynamic>;
    final packId = packJson['id'] as String? ?? rule.id ?? path;
    final ruleIds = (packJson['ruleIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(growable: false);
    out.add(
      PluginRulesContribution(
        pluginId: directory.id,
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
    await loadPluginRulesContributions(directory: directory, bundle: bundle);
  } on Object {
    return;
  }
}

String _normalizeRoot(String path) {
  if (path.endsWith('/')) return path.substring(0, path.length - 1);
  return path;
}
