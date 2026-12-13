import 'dart:io';

import 'package:yaml/yaml.dart';

import '../../domain/capture_auth.dart';
import '../../domain/screenshot_target.dart';

/// Loads [ScreenshotTarget]s from package `catalog/*.yaml`.
class CatalogLoader {
  CatalogLoader({Directory? catalogDir})
    : _catalogDir = catalogDir ?? defaultCatalogDir();

  final Directory _catalogDir;

  /// `pkgs/screenshots/catalog` resolved from CWD (`Luminous/` or package root).
  static Directory defaultCatalogDir() {
    final fromPackage = Directory('catalog');
    if (fromPackage.existsSync()) return fromPackage;
    final fromApp = Directory('pkgs/screenshots/catalog');
    if (fromApp.existsSync()) return fromApp;
    throw StateError(
      'catalog/ not found (cwd=${Directory.current.path}). '
      'Run from Luminous/ or pkgs/screenshots/.',
    );
  }

  /// Package root that owns `catalog/` and `output/`.
  static Directory packageRootFor(Directory catalogDir) => catalogDir.parent;

  List<ScreenshotTarget> load() {
    final indexFile = File('${_catalogDir.path}/index.yaml');
    if (!indexFile.existsSync()) {
      throw StateError('Missing ${indexFile.path}');
    }
    final index = loadYaml(indexFile.readAsStringSync()) as YamlMap;
    final groups = (index['groups'] as YamlList).cast<String>();

    final out = <ScreenshotTarget>[];
    for (final group in groups) {
      final file = File('${_catalogDir.path}/$group.yaml');
      if (!file.existsSync()) {
        throw StateError('Missing catalog group file: ${file.path}');
      }
      final doc = loadYaml(file.readAsStringSync()) as YamlMap;
      final fileGroup = doc['group'] as String? ?? group;
      final targets = doc['targets'] as YamlList? ?? YamlList();
      for (final raw in targets) {
        final map = raw as YamlMap;
        out.add(
          ScreenshotTarget(
            group: fileGroup,
            id: map['id'] as String,
            route: map['route'] as String,
            note: map['note'] as String?,
            auth: captureAuthFromYaml(map['auth'] as String?),
            expectVisible: _stringList(map['expectVisible']),
            settle: Duration(milliseconds: (map['settleMs'] as int?) ?? 100),
            frames: (map['frames'] as int?) ?? 8,
          ),
        );
      }
    }
    return out;
  }

  static List<String>? _stringList(Object? value) {
    if (value == null) return null;
    return (value as YamlList).map((e) => '$e').toList();
  }
}
