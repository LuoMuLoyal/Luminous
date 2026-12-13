import 'dart:io';

import 'package:yaml/yaml.dart';

/// Resolves `pkgs/screenshots/fixtures/data` from App or package cwd.
Directory fixtureDataDir() {
  final fromPackage = Directory('fixtures/data');
  if (fromPackage.existsSync()) return fromPackage;
  final fromApp = Directory('pkgs/screenshots/fixtures/data');
  if (fromApp.existsSync()) return fromApp;
  throw StateError('fixtures/data not found (cwd=${Directory.current.path})');
}

YamlMap loadFixtureYaml(String fileName) {
  final file = File('${fixtureDataDir().path}/$fileName');
  if (!file.existsSync()) {
    throw StateError('Missing fixture ${file.path}');
  }
  return loadYaml(file.readAsStringSync()) as YamlMap;
}
