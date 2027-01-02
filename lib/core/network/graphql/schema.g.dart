// GENERATED CODE - DO NOT MODIFY BY HAND
// Source: D:/25080/Documents/VSCodeProject/Lumos/Lucent/docs/reference/generated/schema.graphql
// Generator: scripts/contract/generate_graphql.dart
// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes, require_trailing_commas, type_annotate_public_apis, sort_constructors_first

enum SizesListItem {
  compact('COMPACT'),
  regular('REGULAR'),
  wide('WIDE');

  const SizesListItem(this.wire);
  final String wire;

  static SizesListItem fromJson(Object? value) {
    return switch (value) {
      'COMPACT' => SizesListItem.compact,
      'REGULAR' => SizesListItem.regular,
      'WIDE' => SizesListItem.wide,
      _ => throw FormatException('Unknown SizesListItem: $value'),
    };
  }
}

enum AuthMode2 {
  none('NONE'),
  token('TOKEN'),
  oauth('OAUTH');

  const AuthMode2(this.wire);
  final String wire;

  static AuthMode2 fromJson(Object? value) {
    return switch (value) {
      'NONE' => AuthMode2.none,
      'TOKEN' => AuthMode2.token,
      'OAUTH' => AuthMode2.oauth,
      _ => throw FormatException('Unknown AuthMode2: $value'),
    };
  }
}

enum Transport3 {
  streamablehttp('STREAMABLEHTTP'),
  sse('SSE');

  const Transport3(this.wire);
  final String wire;

  static Transport3 fromJson(Object? value) {
    return switch (value) {
      'STREAMABLEHTTP' => Transport3.streamablehttp,
      'SSE' => Transport3.sse,
      _ => throw FormatException('Unknown Transport3: $value'),
    };
  }
}

enum Type4 {
  boolean('BOOLEAN'),
  string('STRING'),
  number('NUMBER'),
  select('SELECT');

  const Type4(this.wire);
  final String wire;

  static Type4 fromJson(Object? value) {
    return switch (value) {
      'BOOLEAN' => Type4.boolean,
      'STRING' => Type4.string,
      'NUMBER' => Type4.number,
      'SELECT' => Type4.select,
      _ => throw FormatException('Unknown Type4: $value'),
    };
  }
}

enum Kind19 {
  builtin('BUILTIN'),
  declarative('DECLARATIVE'),
  server('SERVER');

  const Kind19(this.wire);
  final String wire;

  static Kind19 fromJson(Object? value) {
    return switch (value) {
      'BUILTIN' => Kind19.builtin,
      'DECLARATIVE' => Kind19.declarative,
      'SERVER' => Kind19.server,
      _ => throw FormatException('Unknown Kind19: $value'),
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
    required this.contributions,
    required this.defaultEnabled,
    required this.dependencies,
    this.description,
    required this.id,
    required this.kind,
    required this.minAppVersion,
    required this.name,
    required this.network,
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

  final PluginDirectoryResponseItemsContributions contributions;
  final bool defaultEnabled;
  final PluginDirectoryResponseItemsDependencies dependencies;
  final Object? description;
  final String id;
  final Kind19 kind;
  final String minAppVersion;
  final Object name;
  final PluginDirectoryResponseItemsNetwork network;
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
        contributions: PluginDirectoryResponseItemsContributions.fromJson(
          Map<String, dynamic>.from(json['contributions'] as Map),
        ),
        defaultEnabled: json['defaultEnabled'] as bool,
        dependencies: PluginDirectoryResponseItemsDependencies.fromJson(
          Map<String, dynamic>.from(json['dependencies'] as Map),
        ),
        description: json['description'],
        id: json['id'] as String,
        kind: Kind19.fromJson(json['kind']),
        minAppVersion: json['minAppVersion'] as String,
        name: json['name'],
        network: PluginDirectoryResponseItemsNetwork.fromJson(
          Map<String, dynamic>.from(json['network'] as Map),
        ),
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

class PluginDirectoryResponseItemsContributions {
  const PluginDirectoryResponseItemsContributions({
    required this.actions,
    required this.assets,
    required this.components,
    required this.connectors,
    required this.layoutTemplates,
    required this.models,
    required this.routes,
    required this.rules,
    required this.services,
    required this.settings,
    required this.skills,
    required this.tabs,
    required this.tools,
  });

  final List<PluginDirectoryResponseItemsContributionsActions?> actions;
  final List<PluginDirectoryResponseItemsContributionsAssets?> assets;
  final List<PluginDirectoryResponseItemsContributionsComponents?> components;
  final List<PluginDirectoryResponseItemsContributionsConnectors?> connectors;
  final List<PluginDirectoryResponseItemsContributionsLayoutTemplates?>
  layoutTemplates;
  final List<Object?> models;
  final List<PluginDirectoryResponseItemsContributionsRoutes?> routes;
  final List<PluginDirectoryResponseItemsContributionsRules?> rules;
  final List<PluginDirectoryResponseItemsContributionsServices?> services;
  final List<PluginDirectoryResponseItemsContributionsSettings?> settings;
  final List<PluginDirectoryResponseItemsContributionsSkills?> skills;
  final List<PluginDirectoryResponseItemsContributionsTabs?> tabs;
  final List<PluginDirectoryResponseItemsContributionsTools?> tools;

  factory PluginDirectoryResponseItemsContributions.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributions(
    actions: (json['actions'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsActions.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    assets: (json['assets'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsAssets.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    components: (json['components'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsComponents.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    connectors: (json['connectors'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsConnectors.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    layoutTemplates: (json['layoutTemplates'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsLayoutTemplates.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    models: (json['models'] as List<dynamic>? ?? const [])
        .map((dynamic item) => item)
        .toList(growable: false),
    routes: (json['routes'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsRoutes.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    rules: (json['rules'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsRules.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    services: (json['services'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsServices.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    settings: (json['settings'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsSettings.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    skills: (json['skills'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsSkills.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    tabs: (json['tabs'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsTabs.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
    tools: (json['tools'] as List<dynamic>? ?? const [])
        .map(
          (dynamic item) => item == null
              ? null
              : PluginDirectoryResponseItemsContributionsTools.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
        )
        .toList(growable: false),
  );
}

class PluginDirectoryResponseItemsContributionsActions {
  const PluginDirectoryResponseItemsContributionsActions({
    this.description,
    required this.id,
    required this.title,
  });

  final Object? description;
  final String id;
  final Object title;

  factory PluginDirectoryResponseItemsContributionsActions.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsActions(
    description: json['description'],
    id: json['id'] as String,
    title: json['title'],
  );
}

class PluginDirectoryResponseItemsContributionsAssets {
  const PluginDirectoryResponseItemsContributionsAssets({
    required this.id,
    this.kind,
    required this.path,
    this.sha256,
  });

  final String id;
  final String? kind;
  final String path;
  final String? sha256;

  factory PluginDirectoryResponseItemsContributionsAssets.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsAssets(
    id: json['id'] as String,
    kind: json['kind'] == null ? null : json['kind'] as String,
    path: json['path'] as String,
    sha256: json['sha256'] == null ? null : json['sha256'] as String,
  );
}

class PluginDirectoryResponseItemsContributionsComponents {
  const PluginDirectoryResponseItemsContributionsComponents({
    this.configSchema,
    this.data,
    required this.id,
    this.render,
    this.sizes,
    this.surfaces,
  });

  final String? configSchema;
  final List<Object?>? data;
  final String id;
  final Object? render;
  final List<SizesListItem?>? sizes;
  final List<String?>? surfaces;

  factory PluginDirectoryResponseItemsContributionsComponents.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsComponents(
    configSchema: json['configSchema'] == null
        ? null
        : json['configSchema'] as String,
    data: json['data'] == null
        ? null
        : (json['data'] as List<dynamic>? ?? const [])
              .map((dynamic item) => item)
              .toList(growable: false),
    id: json['id'] as String,
    render: json['render'],
    sizes: json['sizes'] == null
        ? null
        : (json['sizes'] as List<dynamic>? ?? const [])
              .map(
                (dynamic item) =>
                    item == null ? null : SizesListItem.fromJson(item),
              )
              .toList(growable: false),
    surfaces: json['surfaces'] == null
        ? null
        : (json['surfaces'] as List<dynamic>? ?? const [])
              .map((dynamic item) => item == null ? null : item as String)
              .toList(growable: false),
  );
}

class PluginDirectoryResponseItemsContributionsConnectors {
  const PluginDirectoryResponseItemsContributionsConnectors({
    required this.authMode,
    required this.displayName,
    required this.slug,
    this.transport,
    required this.url,
  });

  final AuthMode2 authMode;
  final String displayName;
  final String slug;
  final Transport3? transport;
  final String url;

  factory PluginDirectoryResponseItemsContributionsConnectors.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsConnectors(
    authMode: AuthMode2.fromJson(json['authMode']),
    displayName: json['displayName'] as String,
    slug: json['slug'] as String,
    transport: json['transport'] == null
        ? null
        : Transport3.fromJson(json['transport']),
    url: json['url'] as String,
  );
}

class PluginDirectoryResponseItemsContributionsLayoutTemplates {
  const PluginDirectoryResponseItemsContributionsLayoutTemplates({
    required this.id,
    this.isDefault,
    required this.path,
    required this.surface,
  });

  final String id;
  final bool? isDefault;
  final String path;
  final String surface;

  factory PluginDirectoryResponseItemsContributionsLayoutTemplates.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsLayoutTemplates(
    id: json['id'] as String,
    isDefault: json['isDefault'] == null ? null : json['isDefault'] as bool,
    path: json['path'] as String,
    surface: json['surface'] as String,
  );
}

class PluginDirectoryResponseItemsContributionsRoutes {
  const PluginDirectoryResponseItemsContributionsRoutes({
    required this.component,
    this.description,
    required this.id,
    required this.path,
    this.public,
    required this.title,
  });

  final String component;
  final Object? description;
  final String id;
  final String path;
  final bool? public;
  final Object title;

  factory PluginDirectoryResponseItemsContributionsRoutes.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsRoutes(
    component: json['component'] as String,
    description: json['description'],
    id: json['id'] as String,
    path: json['path'] as String,
    public: json['public'] == null ? null : json['public'] as bool,
    title: json['title'],
  );
}

class PluginDirectoryResponseItemsContributionsRules {
  const PluginDirectoryResponseItemsContributionsRules({
    this.id,
    this.path,
    this.ruleIds,
  });

  final String? id;
  final String? path;
  final List<String?>? ruleIds;

  factory PluginDirectoryResponseItemsContributionsRules.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsRules(
    id: json['id'] == null ? null : json['id'] as String,
    path: json['path'] == null ? null : json['path'] as String,
    ruleIds: json['ruleIds'] == null
        ? null
        : (json['ruleIds'] as List<dynamic>? ?? const [])
              .map((dynamic item) => item == null ? null : item as String)
              .toList(growable: false),
  );
}

class PluginDirectoryResponseItemsContributionsServices {
  const PluginDirectoryResponseItemsContributionsServices({
    this.description,
    required this.id,
    required this.title,
  });

  final Object? description;
  final String id;
  final Object title;

  factory PluginDirectoryResponseItemsContributionsServices.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsServices(
    description: json['description'],
    id: json['id'] as String,
    title: json['title'],
  );
}

class PluginDirectoryResponseItemsContributionsSettings {
  const PluginDirectoryResponseItemsContributionsSettings({
    this.defaultValue,
    this.description,
    required this.key,
    this.options,
    required this.title,
    required this.type,
  });

  final Object? defaultValue;
  final Object? description;
  final String key;
  final List<PluginDirectoryResponseItemsContributionsSettingsOptions?>?
  options;
  final Object title;
  final Type4 type;

  factory PluginDirectoryResponseItemsContributionsSettings.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsSettings(
    defaultValue: json['defaultValue'],
    description: json['description'],
    key: json['key'] as String,
    options: json['options'] == null
        ? null
        : (json['options'] as List<dynamic>? ?? const [])
              .map(
                (dynamic item) => item == null
                    ? null
                    : PluginDirectoryResponseItemsContributionsSettingsOptions.fromJson(
                        Map<String, dynamic>.from(item as Map),
                      ),
              )
              .toList(growable: false),
    title: json['title'],
    type: Type4.fromJson(json['type']),
  );
}

class PluginDirectoryResponseItemsContributionsSettingsOptions {
  const PluginDirectoryResponseItemsContributionsSettingsOptions({
    required this.label,
    required this.value,
  });

  final Object label;
  final String value;

  factory PluginDirectoryResponseItemsContributionsSettingsOptions.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsSettingsOptions(
    label: json['label'],
    value: json['value'] as String,
  );
}

class PluginDirectoryResponseItemsContributionsSkills {
  const PluginDirectoryResponseItemsContributionsSkills({required this.path});

  final String path;

  factory PluginDirectoryResponseItemsContributionsSkills.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsSkills(
    path: json['path'] as String,
  );
}

class PluginDirectoryResponseItemsContributionsTabs {
  const PluginDirectoryResponseItemsContributionsTabs({
    this.defaultVisible,
    this.group,
    this.icon,
    required this.id,
    this.order,
    required this.path,
    this.public,
    this.special,
    required this.title,
  });

  final bool? defaultVisible;
  final Object? group;
  final String? icon;
  final String id;
  final int? order;
  final String path;
  final bool? public;
  final bool? special;
  final Object title;

  factory PluginDirectoryResponseItemsContributionsTabs.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsTabs(
    defaultVisible: json['defaultVisible'] == null
        ? null
        : json['defaultVisible'] as bool,
    group: json['group'],
    icon: json['icon'] == null ? null : json['icon'] as String,
    id: json['id'] as String,
    order: json['order'] == null ? null : json['order'] as int,
    path: json['path'] as String,
    public: json['public'] == null ? null : json['public'] as bool,
    special: json['special'] == null ? null : json['special'] as bool,
    title: json['title'],
  );
}

class PluginDirectoryResponseItemsContributionsTools {
  const PluginDirectoryResponseItemsContributionsTools({
    required this.description,
    required this.inputSchema,
    required this.name,
  });

  final String description;
  final Object inputSchema;
  final String name;

  factory PluginDirectoryResponseItemsContributionsTools.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsContributionsTools(
    description: json['description'] as String,
    inputSchema: json['inputSchema'],
    name: json['name'] as String,
  );
}

class PluginDirectoryResponseItemsDependencies {
  const PluginDirectoryResponseItemsDependencies({required this.plugins});

  final List<String?> plugins;

  factory PluginDirectoryResponseItemsDependencies.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsDependencies(
    plugins: (json['plugins'] as List<dynamic>? ?? const [])
        .map((dynamic item) => item == null ? null : item as String)
        .toList(growable: false),
  );
}

class PluginDirectoryResponseItemsNetwork {
  const PluginDirectoryResponseItemsNetwork({required this.allowedDomains});

  final List<String?> allowedDomains;

  factory PluginDirectoryResponseItemsNetwork.fromJson(
    Map<String, dynamic> json,
  ) => PluginDirectoryResponseItemsNetwork(
    allowedDomains: (json['allowedDomains'] as List<dynamic>? ?? const [])
        .map((dynamic item) => item == null ? null : item as String)
        .toList(growable: false),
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
        contributions {
          actions {
            description
            id
            title
          }
          assets {
            id
            kind
            path
            sha256
          }
          components {
            configSchema
            data
            id
            render
            sizes
            surfaces
          }
          connectors {
            authMode
            displayName
            slug
            transport
            url
          }
          layoutTemplates {
            id
            isDefault
            path
            surface
          }
          models
          routes {
            component
            description
            id
            path
            public
            title
          }
          rules {
            id
            path
            ruleIds
          }
          services {
            description
            id
            title
          }
          settings {
            defaultValue
            description
            key
            options {
              label
              value
            }
            title
            type
          }
          skills {
            path
          }
          tabs {
            defaultVisible
            group
            icon
            id
            order
            path
            public
            special
            title
          }
          tools {
            description
            inputSchema
            name
          }
        }
        defaultEnabled
        dependencies {
          plugins
        }
        description
        id
        kind
        minAppVersion
        name
        network {
          allowedDomains
        }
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
