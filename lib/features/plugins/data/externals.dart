import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:json_schema/json_schema.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';

/// Persists externally installed declarative plugin packages as JSON in KV.
class ExternalPluginStore {
  const ExternalPluginStore(this._store);

  final KvStore _store;

  static const String storageKey = 'plugins.external.installed';

  List<ExternalPluginRecord> load() {
    final raw = _store.getOrNull<String>(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final records = <ExternalPluginRecord>[];
      for (final entry in decoded) {
        if (entry is! Map) continue;
        try {
          records.add(
            ExternalPluginRecord.fromJson(Map<String, Object?>.from(entry)),
          );
        } on Object {
          // Skip a single corrupt record instead of losing every installed plugin.
        }
      }
      return records;
    } on Object {
      return const [];
    }
  }

  Future<void> save(List<ExternalPluginRecord> records) {
    return _store.set(
      storageKey,
      jsonEncode([for (final record in records) record.toJson()]),
    );
  }
}

/// Parsed external plugin package: manifest-derived directory item plus inline
/// text assets keyed by relative path.
class ExternalPluginPackage {
  const ExternalPluginPackage({
    required this.directory,
    required this.assets,
    this.executable,
  });

  final PluginDirectoryItem directory;
  final Map<String, String> assets;
  final ExternalPluginExecutable? executable;
}

class ExternalPluginPackageParseResult {
  const ExternalPluginPackageParseResult.success(this.package) : error = null;
  const ExternalPluginPackageParseResult.failure(this.error) : package = null;

  final ExternalPluginPackage? package;
  final String? error;
}

/// Parses and schema-validates an external plugin package JSON document.
///
/// Accepts either a raw `plugin.json` manifest or a package envelope:
/// `{ "manifest": {...plugin.json...}, "assets": { "path": "text content" }, "executable": {...} }`.
/// `executable` is optional and must carry source plus Ed25519 signature metadata.
class ExternalPluginPackageCodec {
  const ExternalPluginPackageCodec();

  static const String manifestSchemaAsset =
      'plugins/schemas/plugin.schema.json';
  static Future<JsonSchema>? _schemaFuture;

  static Future<JsonSchema> _schema() {
    return _schemaFuture ??= () async {
      final raw = await rootBundle.loadString(manifestSchemaAsset);
      return JsonSchema.create(jsonDecode(raw));
    }();
  }

  Future<ExternalPluginPackageParseResult> parse(String source) async {
    Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      return ExternalPluginPackageParseResult.failure(
        'invalid JSON: ${error.message}',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      return const ExternalPluginPackageParseResult.failure(
        'package root must be a JSON object',
      );
    }
    if (decoded.containsKey('manifest')) {
      for (final key in decoded.keys) {
        if (key != 'manifest' && key != 'assets' && key != 'executable') {
          return ExternalPluginPackageParseResult.failure(
            'unsupported package section "$key": only manifest, text assets '
            'and an executable module are supported',
          );
        }
      }
    }
    final manifestRaw = decoded['manifest'] ?? decoded;
    if (manifestRaw is! Map) {
      return const ExternalPluginPackageParseResult.failure(
        'manifest must be a JSON object',
      );
    }
    final manifest = Map<String, dynamic>.from(manifestRaw);
    final assetsRaw = decoded['manifest'] == null
        ? const <String, dynamic>{}
        : decoded['assets'];
    final assets = <String, String>{};
    if (assetsRaw != null) {
      if (assetsRaw is! Map) {
        return const ExternalPluginPackageParseResult.failure(
          'assets must be an object of path → text',
        );
      }
      for (final entry in assetsRaw.entries) {
        if (entry.value is! String) {
          return ExternalPluginPackageParseResult.failure(
            'asset ${entry.key} must be a text string',
          );
        }
        final assetPath = entry.key.toString();
        if (_isExecutableAssetPath(assetPath)) {
          return ExternalPluginPackageParseResult.failure(
            'asset "$assetPath" looks executable: executable code must use '
            'the signed package executable section',
          );
        }
        assets[assetPath] = entry.value as String;
      }
    }

    final schema = await _schema();
    final validation = schema.validate(manifest);
    if (!validation.isValid) {
      return ExternalPluginPackageParseResult.failure(
        validation.errors.map((issue) => issue.toString()).join('; '),
      );
    }
    final kind = manifest['kind'];
    if (kind != 'declarative') {
      return ExternalPluginPackageParseResult.failure(
        'plugin kind "$kind" is not loadable as an external package: only '
        'declarative plugins are supported; executable modules use the '
        'package executable section',
      );
    }
    ExternalPluginExecutable? executable;
    if (decoded.containsKey('manifest') && decoded.containsKey('executable')) {
      final parsed = _parseExecutable(decoded['executable']);
      if (parsed.$2 != null) {
        return ExternalPluginPackageParseResult.failure(parsed.$2!);
      }
      executable = parsed.$1;
    }
    return ExternalPluginPackageParseResult.success(
      ExternalPluginPackage(
        directory: _toDirectoryItem(manifest),
        assets: Map<String, String>.unmodifiable(assets),
        executable: executable,
      ),
    );
  }

  static const int maxExecutableSourceBytes = 256 * 1024;
  static final RegExp _identifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');
  static const Set<String> _executableKeys = {
    'runtime',
    'entrypoint',
    'source',
    'signatureAlgorithm',
    'signatureKeyId',
    'signatureValue',
  };

  (ExternalPluginExecutable?, String?) _parseExecutable(Object? raw) {
    if (raw is! Map) {
      return (null, 'executable must be a JSON object');
    }
    final map = Map<String, dynamic>.from(raw);
    for (final key in map.keys) {
      if (!_executableKeys.contains(key)) {
        return (null, 'unsupported executable field "$key"');
      }
    }
    for (final key in _executableKeys) {
      if (map[key] is! String || (map[key] as String).isEmpty) {
        return (null, 'executable.$key must be a non-empty string');
      }
    }
    final runtime = switch (map['runtime'] as String) {
      'javascript' => ExecutablePluginRuntime.javascript,
      'wasm' => ExecutablePluginRuntime.wasm,
      _ => null,
    };
    if (runtime == null) {
      return (null, 'unsupported executable runtime "${map['runtime']}"');
    }
    final entrypoint = map['entrypoint'] as String;
    if (!_identifier.hasMatch(entrypoint)) {
      return (null, 'executable.entrypoint must be a JavaScript identifier');
    }
    final source = map['source'] as String;
    if (utf8.encode(source).length > maxExecutableSourceBytes) {
      return (
        null,
        'executable.source exceeds $maxExecutableSourceBytes bytes',
      );
    }
    return (
      ExternalPluginExecutable(
        runtime: runtime,
        entrypoint: entrypoint,
        source: source,
        signatureAlgorithm: map['signatureAlgorithm'] as String,
        signatureKeyId: map['signatureKeyId'] as String,
        signatureValue: map['signatureValue'] as String,
      ),
      null,
    );
  }

  PluginDirectoryItem _toDirectoryItem(Map<String, dynamic> manifest) {
    final id = manifest['id'] as String;
    final publisher = _map(manifest['publisher']);
    final host = _map(manifest['host']);
    final distribution = _map(manifest['distribution']);
    final contributes = _map(manifest['contributes']);
    final dependencies = manifest['dependencies'] is Map
        ? _map(manifest['dependencies'])
        : const <String, dynamic>{};
    return PluginDirectoryItem(
      id: id,
      name: _stringMap(manifest['name']),
      description: manifest['description'] == null
          ? null
          : _stringMap(manifest['description']),
      publisher: publisher['id'] as String,
      tier: _tier(publisher['tier'] as String),
      kind: _kind(manifest['kind'] as String),
      version: manifest['version'] as String,
      minAppVersion: host['minAppVersion'] as String,
      pluginApi: host['pluginApi'] as String,
      path: 'plugins/ext/$id/',
      permissions: [
        for (final raw in manifest['permissions'] as List? ?? const [])
          if (raw is Map)
            PluginPermission(
              scope: raw['scope'] as String,
              reason: raw['reason'] as String,
              resources: [
                for (final resource in raw['resources'] as List? ?? const [])
                  if (resource is String) resource,
              ],
            ),
      ],
      removable: distribution['removable'] as bool? ?? true,
      safetyCritical: distribution['safetyCritical'] as bool? ?? false,
      defaultEnabled: distribution['defaultEnabled'] as bool? ?? false,
      network: PluginNetworkDeclaration.fromJson(
        manifest['network'] is Map
            ? _map(manifest['network'])
            : const <String, Object?>{},
      ),
      contributions: PluginContributions.fromJson(
        Map<String, Object?>.from(contributes),
      ),
      dependencies: PluginDependencyDeclaration.fromJson(
        Map<String, Object?>.from(dependencies),
      ),
    );
  }

  static const Set<String> _executableAssetExtensions = {
    'wasm',
    'js',
    'mjs',
    'cjs',
    'so',
    'dll',
    'dylib',
    'exe',
    'bin',
    'jar',
  };

  static bool _isExecutableAssetPath(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0 || dot == path.length - 1) return false;
    return _executableAssetExtensions.contains(
      path.substring(dot + 1).toLowerCase(),
    );
  }

  static Map<String, dynamic> _map(Object? raw) =>
      raw is Map ? Map<String, dynamic>.from(raw) : const <String, dynamic>{};

  static Map<String, String> _stringMap(Object? raw) {
    final map = _map(raw);
    return {
      for (final entry in map.entries)
        if (entry.value is String) entry.key: entry.value as String,
    };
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
