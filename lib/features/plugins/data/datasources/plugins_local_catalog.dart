import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:json_schema/json_schema.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_compatibility.dart';
import 'package:luminous/features/plugins/domain/services/plugin_permissions.dart';

/// Loads the in-app `plugins/` index + manifests (offline / Lucent fallback).
class PluginsLocalCatalog {
  PluginsLocalCatalog({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const indexAsset = 'plugins/index.json';
  static const indexSchemaAsset = 'plugins/schemas/index.schema.json';
  static const pluginSchemaAsset = 'plugins/schemas/plugin.schema.json';

  /// Returns directory items compatible with [appVersion], or an empty list
  /// when assets are missing / invalid (caller keeps remote as primary).
  Future<List<PluginDirectoryItem>> loadCompatible({
    required String appVersion,
    String hostPluginApi = kHostPluginApi,
  }) async {
    final indexSchema = JsonSchema.create(
      jsonDecode(await _bundle.loadString(indexSchemaAsset)),
    );
    final pluginSchema = JsonSchema.create(
      jsonDecode(await _bundle.loadString(pluginSchemaAsset)),
    );

    final indexJson =
        jsonDecode(await _bundle.loadString(indexAsset))
            as Map<String, dynamic>;
    final indexErrors = indexSchema.validate(indexJson);
    if (!indexErrors.isValid) {
      throw StateError(
        'plugins/index.json failed schema: ${indexErrors.errors}',
      );
    }

    final blocked = <String, Set<String>>{};
    final blockedRaw = indexJson['blocked'] as List<dynamic>? ?? const [];
    for (final rule in blockedRaw) {
      final map = rule as Map<String, dynamic>;
      final id = map['id'] as String;
      final versions = (map['versions'] as List<dynamic>? ?? const [])
          .map((value) => value as String)
          .toSet();
      blocked[id] = versions;
    }

    final items = <PluginDirectoryItem>[];
    final plugins = indexJson['plugins'] as List<dynamic>;
    for (final raw in plugins) {
      final entry = raw as Map<String, dynamic>;
      final id = entry['id'] as String;
      final versions = (entry['versions'] as List<dynamic>)
          .map((value) {
            final map = value as Map<String, dynamic>;
            return PluginIndexVersion(
              version: map['version'] as String,
              minAppVersion: map['minAppVersion'] as String,
              pluginApi: map['pluginApi'] as String,
              path: map['path'] as String,
            );
          })
          .toList(growable: false);

      final chosen = selectCompatibleVersion(
        versions: versions,
        appVersion: appVersion,
        hostPluginApi: hostPluginApi,
        blockedVersions: blocked[id] ?? const {},
      );
      if (chosen == null) continue;

      final manifestPath = _manifestAssetPath(chosen.path);
      final manifestJson =
          jsonDecode(await _bundle.loadString(manifestPath))
              as Map<String, dynamic>;
      final manifestErrors = pluginSchema.validate(manifestJson);
      if (!manifestErrors.isValid) {
        throw StateError(
          '$manifestPath failed schema: ${manifestErrors.errors}',
        );
      }
      final contributes = manifestJson['contributes'];
      final contributions = contributes is Map
          ? PluginContributions.fromJson(Map<String, Object?>.from(contributes))
          : PluginContributions.empty;
      final permissions = _permissions(manifestJson['permissions']);
      final dependenciesRaw = manifestJson['dependencies'];
      final dependencies =
          dependenciesRaw is Map && dependenciesRaw['plugins'] is List
          ? PluginDependencyDeclaration(
              plugins: [
                for (final plugin in dependenciesRaw['plugins'] as List)
                  if (plugin is String && plugin.isNotEmpty) plugin,
              ],
            )
          : const PluginDependencyDeclaration();
      final violations = pluginContributionPermissionViolations(
        contributions: contributions,
        permissions: permissions,
      );
      if (violations.isNotEmpty) {
        throw StateError(
          '$manifestPath declares contributions beyond its permissions: '
          '${violations.join('; ')}',
        );
      }

      items.add(
        directoryItemFromManifest(
          id: id,
          name: _localeMap(entry['name']),
          description: _optionalLocaleMap(manifestJson['description']),
          publisher: entry['publisher'] as String,
          tier: _tier(entry['tier'] as String),
          kind: _kind(entry['kind'] as String),
          chosen: chosen,
          permissions: permissions,
          removable:
              (manifestJson['distribution']
                      as Map<String, dynamic>)['removable']
                  as bool,
          safetyCritical:
              (manifestJson['distribution']
                      as Map<String, dynamic>)['safetyCritical']
                  as bool,
          defaultEnabled:
              (manifestJson['distribution']
                      as Map<String, dynamic>)['defaultEnabled']
                  as bool,
          network: manifestJson['network'] is Map
              ? PluginNetworkDeclaration.fromJson(
                  Map<String, Object?>.from(manifestJson['network'] as Map),
                )
              : const PluginNetworkDeclaration(),
          contributions: contributions,
          dependencies: dependencies,
        ),
      );
    }
    return items;
  }

  static String _manifestAssetPath(String path) {
    final trimmed = path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    return '$trimmed/plugin.json';
  }

  static Map<String, String> _localeMap(Object? raw) {
    final map = raw as Map<String, dynamic>;
    return map.map((key, value) => MapEntry(key, value as String));
  }

  static Map<String, String>? _optionalLocaleMap(Object? raw) {
    if (raw == null) return null;
    return _localeMap(raw);
  }

  static List<PluginPermission> _permissions(Object? raw) {
    if (raw is! List<dynamic>) return const [];
    return [
      for (final item in raw)
        PluginPermission(
          scope: (item as Map<String, dynamic>)['scope'] as String,
          reason: item['reason'] as String,
          resources: (item['resources'] as List<dynamic>? ?? const [])
              .map((value) => value as String)
              .toList(growable: false),
        ),
    ];
  }

  static PluginTier _tier(String value) => switch (value) {
    'official' => PluginTier.official,
    'community' => PluginTier.community,
    'private' => PluginTier.private,
    _ => PluginTier.unknown,
  };

  static PluginKind _kind(String value) => switch (value) {
    'builtin' => PluginKind.builtin,
    'declarative' => PluginKind.declarative,
    'server' => PluginKind.server,
    _ => PluginKind.unknown,
  };
}
