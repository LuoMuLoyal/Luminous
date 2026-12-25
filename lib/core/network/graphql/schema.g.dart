// GENERATED CODE - DO NOT MODIFY BY HAND
// Source: D:/25080/Documents/VSCodeProject/Lumos/Lucent/docs/reference/generated/schema.graphql
// Generator: scripts/contract/generate_graphql.dart
// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes, require_trailing_commas, type_annotate_public_apis, sort_constructors_first

enum Kind18 {
  builtin('BUILTIN'),
  declarative('DECLARATIVE'),
  server('SERVER');

  const Kind18(this.wire);
  final String wire;

  static Kind18 fromJson(Object? value) {
    return switch (value) {
      'BUILTIN' => Kind18.builtin,
      'DECLARATIVE' => Kind18.declarative,
      'SERVER' => Kind18.server,
      _ => throw FormatException('Unknown Kind18: $value'),
    };
  }
}

enum Tier {
  official('OFFICIAL'),
  community('COMMUNITY'),
  private('PRIVATE');

  const Tier(this.wire);
  final String wire;

  static Tier fromJson(Object? value) {
    return switch (value) {
      'OFFICIAL' => Tier.official,
      'COMMUNITY' => Tier.community,
      'PRIVATE' => Tier.private,
      _ => throw FormatException('Unknown Tier: $value'),
    };
  }
}

class PluginDirectoryResponse {
  const PluginDirectoryResponse({required this.blocked, required this.items});

  final List<PluginDirectoryResponseBlocked?> blocked;
  final List<PluginDirectoryResponseItems?> items;

  factory PluginDirectoryResponse.fromJson(Map<String, dynamic> json) =>
      PluginDirectoryResponse(
        blocked: (json['blocked'] as List<dynamic>? ?? const [])
            .map(
              (dynamic item) => item == null
                  ? null
                  : PluginDirectoryResponseBlocked.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ),
            )
            .toList(growable: false),
        items: (json['items'] as List<dynamic>? ?? const [])
            .map(
              (dynamic item) => item == null
                  ? null
                  : PluginDirectoryResponseItems.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ),
            )
            .toList(growable: false),
      );
}

class PluginDirectoryResponseBlocked {
  const PluginDirectoryResponseBlocked({
    required this.id,
    required this.reason,
    required this.versions,
  });

  final String id;
  final String reason;
  final String versions;

  factory PluginDirectoryResponseBlocked.fromJson(Map<String, dynamic> json) =>
      PluginDirectoryResponseBlocked(
        id: json['id'] as String,
        reason: json['reason'] as String,
        versions: json['versions'] as String,
      );
}

class PluginDirectoryResponseItems {
  const PluginDirectoryResponseItems({
    required this.defaultEnabled,
    this.description,
    required this.id,
    required this.kind,
    required this.minAppVersion,
    required this.name,
    required this.path,
    required this.permissions,
    required this.pluginApi,
    required this.publisher,
    required this.removable,
    required this.safetyCritical,
    this.sha256,
    this.signature,
    required this.tier,
    required this.version,
  });

  final bool defaultEnabled;
  final Object? description;
  final String id;
  final Kind18 kind;
  final String minAppVersion;
  final Object name;
  final String path;
  final List<PluginDirectoryResponseItemsPermissions?> permissions;
  final String pluginApi;
  final String publisher;
  final bool removable;
  final bool safetyCritical;
  final String? sha256;
  final String? signature;
  final Tier tier;
  final String version;

  factory PluginDirectoryResponseItems.fromJson(Map<String, dynamic> json) =>
      PluginDirectoryResponseItems(
        defaultEnabled: json['defaultEnabled'] as bool,
        description: json['description'],
        id: json['id'] as String,
        kind: Kind18.fromJson(json['kind']),
        minAppVersion: json['minAppVersion'] as String,
        name: json['name'],
        path: json['path'] as String,
        permissions: (json['permissions'] as List<dynamic>? ?? const [])
            .map(
              (dynamic item) => item == null
                  ? null
                  : PluginDirectoryResponseItemsPermissions.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ),
            )
            .toList(growable: false),
        pluginApi: json['pluginApi'] as String,
        publisher: json['publisher'] as String,
        removable: json['removable'] as bool,
        safetyCritical: json['safetyCritical'] as bool,
        sha256: json['sha256'] == null ? null : json['sha256'] as String,
        signature: json['signature'] == null
            ? null
            : json['signature'] as String,
        tier: Tier.fromJson(json['tier']),
        version: json['version'] as String,
      );
}

class PluginDirectoryResponseItemsPermissions {
  const PluginDirectoryResponseItemsPermissions({
    required this.reason,
    this.resources,
    required this.scope,
  });

  final String reason;
  final List<String?>? resources;
  final String scope;

  factory PluginDirectoryResponseItemsPermissions.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsPermissions(
    reason: json['reason'] as String,
    resources: json['resources'] == null
        ? null
        : (json['resources'] as List<dynamic>? ?? const [])
              .map((dynamic item) => item == null ? null : item as String)
              .toList(growable: false),
    scope: json['scope'] as String,
  );
}

class PluginInstallListResponse {
  const PluginInstallListResponse({required this.items});

  final List<PluginInstallListResponseItems?> items;

  factory PluginInstallListResponse.fromJson(Map<String, dynamic> json) =>
      PluginInstallListResponse(
        items: (json['items'] as List<dynamic>? ?? const [])
            .map(
              (dynamic item) => item == null
                  ? null
                  : PluginInstallListResponseItems.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ),
            )
            .toList(growable: false),
      );
}

class PluginInstallListResponseItems {
  const PluginInstallListResponseItems({
    required this.enabled,
    required this.pluginId,
    required this.revision,
    required this.updatedAt,
    required this.version,
  });

  final bool enabled;
  final String pluginId;
  final int revision;
  final String updatedAt;
  final String version;

  factory PluginInstallListResponseItems.fromJson(Map<String, dynamic> json) =>
      PluginInstallListResponseItems(
        enabled: json['enabled'] as bool,
        pluginId: json['pluginId'] as String,
        revision: json['revision'] as int,
        updatedAt: json['updatedAt'] as String,
        version: json['version'] as String,
      );
}

class SavePluginInstallRequestInput {
  const SavePluginInstallRequestInput({
    required this.enabled,
    this.ifVersion,
    required this.version,
  });

  final bool enabled;
  final int? ifVersion;
  final String version;

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    if (ifVersion != null) 'ifVersion': ifVersion,
    'version': version,
  };
}

class PluginInstallResponse {
  const PluginInstallResponse({
    required this.enabled,
    required this.pluginId,
    required this.revision,
    required this.updatedAt,
    required this.version,
  });

  final bool enabled;
  final String pluginId;
  final int revision;
  final String updatedAt;
  final String version;

  factory PluginInstallResponse.fromJson(Map<String, dynamic> json) =>
      PluginInstallResponse(
        enabled: json['enabled'] as bool,
        pluginId: json['pluginId'] as String,
        revision: json['revision'] as int,
        updatedAt: json['updatedAt'] as String,
        version: json['version'] as String,
      );
}

abstract final class GraphqlDocuments {
  const GraphqlDocuments._();

  static const listPluginDirectory = '''
  query listPluginDirectory(\$appVersion: String!) {
    listPluginDirectory(appVersion: \$appVersion) {
      blocked {
        id
        reason
        versions
      }
      items {
        defaultEnabled
        description
        id
        kind
        minAppVersion
        name
        path
        permissions {
          reason
          resources
          scope
        }
        pluginApi
        publisher
        removable
        safetyCritical
        sha256
        signature
        tier
        version
      }
    }
  }
''';

  static const listPluginInstalls = '''
  query listPluginInstalls {
    listPluginInstalls {
      items {
        enabled
        pluginId
        revision
        updatedAt
        version
      }
    }
  }
''';

  static const savePluginInstall = '''
  mutation savePluginInstall(\$pluginId: String!, \$savePluginInstallRequestInput: SavePluginInstallRequestInput!) {
    savePluginInstall(pluginId: \$pluginId, savePluginInstallRequestInput: \$savePluginInstallRequestInput) {
      enabled
      pluginId
      revision
      updatedAt
      version
    }
  }
''';
}
