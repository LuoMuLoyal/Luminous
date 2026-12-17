import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:luminous/features/settings/domain/repositories/skills.dart';
import 'package:luminous/features/settings/domain/services/skill_package.dart';
import 'package:luminous/shared/domain/failure.dart';

/// One `contributes.skills[]` entry resolved to a [SkillDraft].
class PluginSkillContribution {
  const PluginSkillContribution({
    required this.pluginId,
    required this.relativePath,
    required this.draft,
  });

  final String pluginId;
  final String relativePath;
  final SkillDraft draft;
}

/// Loads skill drafts declared under a plugin's `contributes.skills`.
Future<List<PluginSkillContribution>> loadPluginSkillContributions({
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
  final skills = contributes?['skills'] as List<dynamic>? ?? const [];
  if (skills.isEmpty) return const [];

  final out = <PluginSkillContribution>[];
  for (final raw in skills) {
    final path = (raw as Map<String, dynamic>)['path'] as String;
    final skillMd = await assets.loadString('$root/$path');
    final parsed = parseSkillPackage(skillMd: skillMd);
    out.add(
      PluginSkillContribution(
        pluginId: pluginId,
        relativePath: path,
        draft: parsed.draft,
      ),
    );
  }
  return out;
}

/// Installs / enables (or disables) skills contributed by [directory] to match
/// the plugin's enabled state. Does not overwrite an existing skill body.
Future<void> syncPluginSkillContributions({
  required PluginDirectoryItem directory,
  required bool enabled,
  required SkillsRepository skills,
  AssetBundle? bundle,
}) async {
  List<PluginSkillContribution> contributions;
  try {
    contributions = await loadPluginSkillContributions(
      pluginId: directory.id,
      pluginRootPath: directory.path,
      bundle: bundle,
    );
  } on Object {
    // Missing assets or parse errors: leave skills unchanged.
    return;
  }
  if (contributions.isEmpty) return;

  final installedEither = await skills.listInstalled().run();
  final installed = installedEither.fold(
    (LucentFailure _) => const <SkillSummary>[],
    (items) => items,
  );
  final bySlug = {for (final skill in installed) skill.slug: skill};

  for (final contribution in contributions) {
    final existing = bySlug[contribution.draft.slug];
    if (enabled) {
      if (existing == null) {
        final result = await skills.install(contribution.draft).run();
        result.fold((_) {}, (_) {});
      } else if (!existing.enabled) {
        final result = await skills
            .update(id: existing.id, enabled: true)
            .run();
        result.fold((_) {}, (_) {});
      }
    } else if (existing != null && existing.enabled) {
      final result = await skills.update(id: existing.id, enabled: false).run();
      result.fold((_) {}, (_) {});
    }
  }
}

String _normalizeRoot(String path) {
  if (path.endsWith('/')) return path.substring(0, path.length - 1);
  return path;
}
