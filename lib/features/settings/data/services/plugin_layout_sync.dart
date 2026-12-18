import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/composition/layout.dart';
import 'package:luminous/shared/domain/composition/surface.dart';

/// One `contributes.layoutTemplates[]` entry resolved to a [SurfaceLayout].
class PluginLayoutContribution {
  const PluginLayoutContribution({
    required this.pluginId,
    required this.templateId,
    required this.surface,
    required this.layout,
  });

  final String pluginId;
  final String templateId;
  final SurfaceId surface;
  final SurfaceLayout layout;
}

/// Loads layout templates declared under a plugin's `contributes.layoutTemplates`.
Future<List<PluginLayoutContribution>> loadPluginLayoutContributions({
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
  final templates =
      contributes?['layoutTemplates'] as List<dynamic>? ?? const [];
  if (templates.isEmpty) return const [];

  final out = <PluginLayoutContribution>[];
  for (final raw in templates) {
    final entry = raw as Map<String, dynamic>;
    final templateId = entry['id'] as String;
    final surfaceWire = entry['surface'] as String;
    final path = entry['path'] as String;
    final surface = SurfaceId.fromWire(surfaceWire);
    if (surface == null) continue;
    final layoutJson = jsonDecode(await assets.loadString('$root/$path'));
    final layout = SurfaceLayout.fromJson(layoutJson);
    if (layout == null) continue;
    out.add(
      PluginLayoutContribution(
        pluginId: pluginId,
        templateId: templateId,
        surface: surface,
        layout: layout,
      ),
    );
  }
  return out;
}

/// Applies contributed layout templates when [enabled] is true.
///
/// Disabling the plugin does **not** rewrite the surface — the user may have
/// further customized after enable, and HIG settings toggles should not silently
/// discard that work. Re-enable re-applies the template.
Future<void> syncPluginLayoutContributions({
  required PluginDirectoryItem directory,
  required bool enabled,
  required LayoutRepository layouts,
  AssetBundle? bundle,
}) async {
  if (!enabled) return;

  List<PluginLayoutContribution> contributions;
  try {
    contributions = await loadPluginLayoutContributions(
      pluginId: directory.id,
      pluginRootPath: directory.path,
      bundle: bundle,
    );
  } on Object {
    return;
  }
  if (contributions.isEmpty) return;

  for (final contribution in contributions) {
    final result = await layouts
        .write(contribution.surface, contribution.layout)
        .run();
    result.fold((_) {}, (_) {});
  }
}

String _normalizeRoot(String path) {
  if (path.endsWith('/')) return path.substring(0, path.length - 1);
  return path;
}
