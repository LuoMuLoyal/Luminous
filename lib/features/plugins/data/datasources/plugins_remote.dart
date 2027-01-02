import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/graphql/gateway.dart';
import 'package:luminous/core/network/graphql/schema.g.dart' as gql;

/// Thin remote transport for Lucent plugin directory / installs.
///
/// Production uses the generated GraphQL schema gateway when available; the
/// generated REST client remains the fallback used by existing datasource
/// fakes and legacy call sites.
class PluginsRemoteDataSource {
  PluginsRemoteDataSource({required this.api, this.graphql});

  final PluginsApi api;
  final GraphqlGateway? graphql;

  Future<PluginDirectoryResponse> listDirectory({
    required String appVersion,
  }) async {
    final gateway = graphql;
    if (gateway != null) {
      final data = await gateway.query(
        gql.GraphqlDocuments.listPluginDirectory,
        variables: <String, dynamic>{'appVersion': appVersion},
      );
      final payload = requireGraphqlObject(data, 'listPluginDirectory');
      return _toLucentDirectory(gql.PluginDirectoryResponse.fromJson(payload));
    }
    final response = await api.listPluginDirectory(appVersion: appVersion);
    return _require(response.data, 'listPluginDirectory');
  }

  Future<PluginInstallListResponse> listInstalls() async {
    final gateway = graphql;
    if (gateway != null) {
      final data = await gateway.query(gql.GraphqlDocuments.listPluginInstalls);
      final payload = requireGraphqlObject(data, 'listPluginInstalls');
      return _toLucentInstallList(
        gql.PluginInstallListResponse.fromJson(payload),
      );
    }
    final response = await api.listPluginInstalls();
    return _require(response.data, 'listPluginInstalls');
  }

  Future<PluginInstallResponse> saveInstall({
    required String pluginId,
    required SavePluginInstallRequest request,
  }) async {
    final gateway = graphql;
    if (gateway != null) {
      final data = await gateway.query(
        gql.GraphqlDocuments.savePluginInstall,
        variables: <String, dynamic>{
          'pluginId': pluginId,
          'savePluginInstallRequestInput': gql.SavePluginInstallRequestInput(
            version: request.version,
            enabled: request.enabled,
            ifVersion: request.ifVersion,
          ).toJson(),
        },
      );
      final payload = requireGraphqlObject(data, 'savePluginInstall');
      return _toLucentInstallResponse(
        gql.PluginInstallResponse.fromJson(payload),
      );
    }
    final response = await api.savePluginInstall(
      pluginId: pluginId,
      savePluginInstallRequest: request,
    );
    return _require(response.data, 'savePluginInstall');
  }

  T _require<T>(T? data, String operation) {
    if (data == null) {
      throw malformedGraphqlPayload('$operation response body');
    }
    return data;
  }

  PluginDirectoryResponse _toLucentDirectory(
    gql.PluginDirectoryResponse parsed,
  ) {
    return PluginDirectoryResponse(
      items: parsed.items
          .whereType<gql.PluginDirectoryResponseItems>()
          .map(_toLucentDirectoryItem)
          .toList(growable: false),
      blocked: parsed.blocked
          .whereType<gql.PluginDirectoryResponseBlocked>()
          .map(
            (item) => PluginDirectoryResponseBlocked(
              id: item.id,
              versions: item.versions,
              reason: item.reason,
            ),
          )
          .toList(growable: false),
    );
  }

  PluginDirectoryResponseItems _toLucentDirectoryItem(
    gql.PluginDirectoryResponseItems item,
  ) {
    return PluginDirectoryResponseItems(
      id: item.id,
      name: _stringMap(item.name),
      description: item.description == null
          ? null
          : _stringMap(item.description!),
      publisher: item.publisher,
      tier: switch (item.tier) {
        gql.Tier.official => PluginDirectoryResponseItemsTierEnum.official,
        gql.Tier.community => PluginDirectoryResponseItemsTierEnum.community,
        gql.Tier.private => PluginDirectoryResponseItemsTierEnum.private,
      },
      kind: switch (item.kind) {
        gql.Kind19.builtin => PluginDirectoryResponseItemsKindEnum.builtin,
        gql.Kind19.declarative =>
          PluginDirectoryResponseItemsKindEnum.declarative,
        gql.Kind19.server => PluginDirectoryResponseItemsKindEnum.server,
      },
      version: item.version,
      minAppVersion: item.minAppVersion,
      pluginApi: item.pluginApi,
      path: item.path,
      sha256: item.sha256,
      signature: item.signature,
      permissions: item.permissions
          .whereType<gql.PluginDirectoryResponseItemsPermissions>()
          .map(
            (permission) => PluginDirectoryResponseItemsPermissions(
              scope: permission.scope,
              reason: permission.reason,
              resources: permission.resources?.whereType<String>().toList(
                growable: false,
              ),
            ),
          )
          .toList(growable: false),
      removable: item.removable,
      safetyCritical: item.safetyCritical,
      defaultEnabled: item.defaultEnabled,
      network: PluginDirectoryResponseItemsNetwork(
        allowedDomains: item.network.allowedDomains.whereType<String>().toList(
          growable: false,
        ),
      ),
      contributions: _toLucentContributions(item.contributions),
      dependencies: PluginDirectoryResponseItemsDependencies(
        plugins: item.dependencies.plugins.whereType<String>().toList(
          growable: false,
        ),
      ),
    );
  }

  PluginDirectoryResponseItemsContributions _toLucentContributions(
    gql.PluginDirectoryResponseItemsContributions contributions,
  ) {
    return PluginDirectoryResponseItemsContributions(
      components: [
        for (final item in contributions.components)
          if (item != null)
            PluginDirectoryResponseItemsContributionsComponents(
              id: item.id,
              surfaces: item.surfaces?.whereType<String>().toList(
                growable: false,
              ),
              sizes: item.sizes == null
                  ? null
                  : [
                      for (final size in item.sizes!)
                        if (size != null) _toLucentSize(size),
                    ],
              render: item.render is Map
                  ? Map<String, Object>.from(item.render as Map)
                  : null,
              configSchema: item.configSchema,
              data: item.data == null
                  ? null
                  : [
                      for (final raw in item.data!)
                        if (raw is Map) Map<String, Object>.from(raw),
                    ],
            ),
      ],
      layoutTemplates: [
        for (final item in contributions.layoutTemplates)
          if (item != null)
            PluginDirectoryResponseItemsContributionsLayoutTemplates(
              id: item.id,
              surface: item.surface,
              path: item.path,
              isDefault: item.isDefault,
            ),
      ],
      skills: [
        for (final item in contributions.skills)
          if (item != null)
            PluginDirectoryResponseItemsContributionsSkills(path: item.path),
      ],
      connectors: [
        for (final item in contributions.connectors)
          if (item != null)
            PluginDirectoryResponseItemsContributionsConnectors(
              slug: item.slug,
              displayName: item.displayName,
              url: item.url,
              authMode: _toLucentAuthMode(item.authMode),
              transport: switch (item.transport) {
                gql.Transport3.sse =>
                  PluginDirectoryResponseItemsContributionsConnectorsTransportEnum
                      .sse,
                gql.Transport3.streamablehttp =>
                  PluginDirectoryResponseItemsContributionsConnectorsTransportEnum
                      .streamableHttp,
                null => null,
              },
            ),
      ],
      tools: [
        for (final item in contributions.tools)
          if (item != null)
            PluginDirectoryResponseItemsContributionsTools(
              name: item.name,
              description: item.description,
              inputSchema: item.inputSchema is Map
                  ? Map<String, Object>.from(item.inputSchema as Map)
                  : const <String, Object>{},
            ),
      ],
      rules: [
        for (final item in contributions.rules)
          if (item != null)
            PluginDirectoryResponseItemsContributionsRules(
              id: item.id,
              path: item.path,
              ruleIds: item.ruleIds?.whereType<String>().toList(
                growable: false,
              ),
            ),
      ],
      settings: [
        for (final item in contributions.settings)
          if (item != null)
            PluginDirectoryResponseItemsContributionsSettings(
              key: item.key,
              type: switch (item.type) {
                gql.Type4.boolean =>
                  PluginDirectoryResponseItemsContributionsSettingsTypeEnum
                      .boolean,
                gql.Type4.string =>
                  PluginDirectoryResponseItemsContributionsSettingsTypeEnum
                      .string,
                gql.Type4.number =>
                  PluginDirectoryResponseItemsContributionsSettingsTypeEnum
                      .number,
                gql.Type4.select =>
                  PluginDirectoryResponseItemsContributionsSettingsTypeEnum
                      .select,
              },
              title: _stringMap(item.title),
              description: item.description == null
                  ? null
                  : _stringMap(item.description!),
              defaultValue: item.defaultValue,
              options: item.options == null
                  ? null
                  : [
                      for (final option in item.options!)
                        if (option != null)
                          PluginDirectoryResponseItemsContributionsSettingsOptions(
                            value: option.value,
                            label: _stringMap(option.label),
                          ),
                    ],
            ),
      ],
      models: [
        for (final raw in contributions.models)
          if (raw is Map) Map<String, Object>.from(raw),
      ],
      assets: [
        for (final item in contributions.assets)
          if (item != null)
            PluginDirectoryResponseItemsContributionsAssets(
              id: item.id,
              path: item.path,
              kind: item.kind,
              sha256: item.sha256,
            ),
      ],
      tabs: [
        for (final item in contributions.tabs)
          if (item != null)
            PluginDirectoryResponseItemsContributionsTabs(
              id: item.id,
              path: item.path,
              title: _stringMap(item.title),
              group: item.group == null ? null : _stringMap(item.group!),
              icon: item.icon,
              order: item.order,
              defaultVisible: item.defaultVisible,
              special: item.special,
              public: item.public,
            ),
      ],
      services: [
        for (final item in contributions.services)
          if (item != null)
            PluginDirectoryResponseItemsContributionsServices(
              id: item.id,
              title: _stringMap(item.title),
              description: item.description == null
                  ? null
                  : _stringMap(item.description!),
            ),
      ],
      routes: [
        for (final item in contributions.routes)
          if (item != null)
            PluginDirectoryResponseItemsContributionsRoutes(
              id: item.id,
              path: item.path,
              title: _stringMap(item.title),
              description: item.description == null
                  ? null
                  : _stringMap(item.description!),
              component: item.component,
              public: item.public,
            ),
      ],
      actions: [
        for (final item in contributions.actions)
          if (item != null)
            PluginDirectoryResponseItemsContributionsActions(
              id: item.id,
              title: _stringMap(item.title),
              description: item.description == null
                  ? null
                  : _stringMap(item.description!),
            ),
      ],
    );
  }

  PluginDirectoryResponseItemsContributionsComponentsSizesEnum _toLucentSize(
    gql.SizesListItem size,
  ) {
    return switch (size) {
      gql.SizesListItem.compact =>
        PluginDirectoryResponseItemsContributionsComponentsSizesEnum.compact,
      gql.SizesListItem.regular =>
        PluginDirectoryResponseItemsContributionsComponentsSizesEnum.regular,
      gql.SizesListItem.wide =>
        PluginDirectoryResponseItemsContributionsComponentsSizesEnum.wide,
    };
  }

  PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum
  _toLucentAuthMode(gql.AuthMode2 authMode) {
    return switch (authMode) {
      gql.AuthMode2.none =>
        PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum.none,
      gql.AuthMode2.token =>
        PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum.token,
      gql.AuthMode2.oauth =>
        PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum.oauth,
    };
  }

  PluginInstallListResponse _toLucentInstallList(
    gql.PluginInstallListResponse parsed,
  ) {
    return PluginInstallListResponse(
      items: parsed.items
          .whereType<gql.PluginInstallListResponseItems>()
          .map(
            (item) => PluginInstallListResponseItems(
              pluginId: item.pluginId,
              version: item.version,
              enabled: item.enabled,
              revision: item.revision,
              updatedAt: item.updatedAt,
            ),
          )
          .toList(growable: false),
    );
  }

  PluginInstallResponse _toLucentInstallResponse(
    gql.PluginInstallResponse parsed,
  ) {
    return PluginInstallResponse(
      pluginId: parsed.pluginId,
      version: parsed.version,
      enabled: parsed.enabled,
      revision: parsed.revision,
      updatedAt: parsed.updatedAt,
    );
  }

  Map<String, String> _stringMap(Object value) {
    if (value is! Map) {
      throw malformedGraphqlPayload('Localized plugin string map');
    }
    return value.map(
      (key, dynamic entry) => MapEntry(key.toString(), entry.toString()),
    );
  }
}
