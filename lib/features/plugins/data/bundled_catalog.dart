import 'dart:convert';

import 'package:luminous/features/plugins/data/bundled_catalog.generated.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/composition/layout.dart';
import 'package:luminous/shared/domain/composition/surface.dart';

/// Synchronous view of the bundled official plugin catalog.
///
/// The generated JSON is produced from `plugins/index.json`, each manifest and
/// referenced layout assets by `scripts/plugins/generate_bundled.dart`. It lets
/// startup build the same manifest-driven component registry, surface ownership
/// and default layouts before any async asset/network load completes.
abstract final class BundledPluginCatalog {
  static final List<PluginDirectoryItem> items = _parseItems();
  static const Map<String, String> layoutJson = bundledLayoutJson;

  static final List<PluginListEntry> entries = [
    for (final item in items)
      PluginListEntry(directory: item, enabled: item.defaultEnabled),
  ];

  static bool defaultEnabled(String pluginId) {
    for (final item in items) {
      if (item.id == pluginId) return item.defaultEnabled;
    }
    return false;
  }

  static SurfaceLayout? defaultLayoutFor(
    SurfaceId surface, {
    required Iterable<PluginListEntry> entries,
  }) {
    for (final entry in entries) {
      if (!entry.enabled) continue;
      for (final template in entry.directory.contributions.layoutTemplates) {
        if (!template.isDefault || template.surface != surface.wireValue) {
          continue;
        }
        final parsed = layoutFor(entry.directory, template);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static SurfaceLayout? layoutFor(
    PluginDirectoryItem item,
    PluginLayoutTemplateContribution template,
  ) {
    final root = item.path.endsWith('/')
        ? item.path.substring(0, item.path.length - 1)
        : item.path;
    final relative = template.path.startsWith('/')
        ? template.path.substring(1)
        : template.path;
    final raw = layoutJson['$root/$relative'];
    if (raw == null || raw.isEmpty) return null;
    return SurfaceLayout.fromJson(jsonDecode(raw));
  }

  static List<PluginDirectoryItem> _parseItems() {
    final decoded = jsonDecode(bundledDirectoryJson);
    if (decoded is! List) return const [];
    return [
      for (final raw in decoded)
        if (raw is Map)
          PluginDirectoryItem.fromJson(Map<String, Object?>.from(raw)),
    ];
  }
}
