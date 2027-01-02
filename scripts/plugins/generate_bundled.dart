import 'dart:convert';
import 'dart:io';

/// Generates the synchronous bundled plugin catalog from `plugins/`.
///
/// Run from the Luminous repository root:
///   dart run scripts/plugins/generate_bundled.dart
void main() {
  final repoRoot = Directory.current.path;
  final indexFile = File('$repoRoot/plugins/index.json');
  final index =
      jsonDecode(indexFile.readAsStringSync()) as Map<String, dynamic>;
  final plugins = (index['plugins'] as List<dynamic>)
      .cast<Map<String, dynamic>>();

  final directoryItems = <Map<String, Object?>>[];
  final layoutJson = <String, String>{};

  for (final entry in plugins) {
    final id = entry['id'] as String;
    final versions = (entry['versions'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final latest = entry['latest'] as String?;
    final version = versions.firstWhere(
      (candidate) => latest == null || candidate['version'] == latest,
      orElse: () => versions.first,
    );
    final pluginPath = version['path'] as String;
    final normalizedRoot = _normalizeRoot(pluginPath);
    final manifestFile = File('$repoRoot/$normalizedRoot/plugin.json');
    final manifest =
        jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    final distribution =
        (manifest['distribution'] as Map<String, dynamic>?) ?? const {};
    final contributes =
        (manifest['contributes'] as Map<String, dynamic>?) ?? const {};
    final templates =
        (contributes['layoutTemplates'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    for (final template in templates) {
      final relative = template['path'] as String?;
      if (relative == null || relative.isEmpty) continue;
      final assetPath = _joinAssetPath(normalizedRoot, relative);
      final layoutFile = File('$repoRoot/$assetPath');
      if (layoutFile.existsSync()) {
        layoutJson[assetPath] = layoutFile.readAsStringSync().trim();
      }
    }

    directoryItems.add({
      'id': id,
      'name': entry['name'],
      if (manifest['description'] != null)
        'description': manifest['description'],
      'publisher': entry['publisher'],
      'tier': entry['tier'],
      'kind': entry['kind'],
      'version': version['version'],
      'minAppVersion': version['minAppVersion'],
      'pluginApi': version['pluginApi'],
      'path': pluginPath,
      'permissions': manifest['permissions'] ?? const [],
      'removable': distribution['removable'] ?? true,
      'safetyCritical': distribution['safetyCritical'] ?? false,
      'defaultEnabled': distribution['defaultEnabled'] ?? false,
      'network': manifest['network'] ?? {'allowedDomains': []},
      'contributions': contributes,
      'dependencies': manifest['dependencies'] ?? {'plugins': []},
    });
  }

  final bundleItems = _readJsonList(Directory('$repoRoot/plugins/bundles'));
  final profileItems = _readJsonList(Directory('$repoRoot/plugins/profiles'));

  final directoryJson = jsonEncode(directoryItems);
  _assertRawSafe(directoryJson, 'directory');
  for (final value in layoutJson.values) {
    _assertRawSafe(value, 'layout');
  }
  final bundlesJson = jsonEncode(bundleItems);
  final profilesJson = jsonEncode(profileItems);
  _assertRawSafe(bundlesJson, 'bundles');
  _assertRawSafe(profilesJson, 'profiles');

  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln('// Source: scripts/plugins/generate_bundled.dart')
    ..writeln("// Run: dart run scripts/plugins/generate_bundled.dart")
    ..writeln()
    ..writeln("const String bundledDirectoryJson = r'''$directoryJson''';")
    ..writeln()
    ..writeln(
      'const Map<String, String> bundledLayoutJson = <String, String>{',
    );
  for (final entry in layoutJson.entries) {
    out.writeln("  '${entry.key}': r'''${entry.value}''',");
  }
  out.writeln('};');
  out.writeln();
  out.writeln("const String bundledBundlesJson = r'''$bundlesJson''';");
  out.writeln();
  out.writeln("const String bundledProfilesJson = r'''$profilesJson''';");

  final target = File(
    '$repoRoot/lib/features/plugins/data/bundled_catalog.generated.dart',
  );
  target.parent.createSync(recursive: true);
  target.writeAsStringSync(out.toString());
  stdout.writeln(
    'Generated ${directoryItems.length} plugins, ${layoutJson.length} layouts, '
    '${bundleItems.length} bundles, ${profileItems.length} profiles -> ${target.path}',
  );
}

String _normalizeRoot(String path) {
  return path.endsWith('/') ? path.substring(0, path.length - 1) : path;
}

String _joinAssetPath(String root, String relative) {
  final rel = relative.startsWith('/') ? relative.substring(1) : relative;
  return '$root/$rel';
}

void _assertRawSafe(String content, String label) {
  if (content.contains("'''")) {
    throw StateError('$label JSON contains a raw triple quote');
  }
}

List<Map<String, dynamic>> _readJsonList(Directory dir) {
  if (!dir.existsSync()) return const [];
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final file in files)
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  ];
}
