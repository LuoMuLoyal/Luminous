import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/graphql/gateway.dart';
import 'package:luminous/core/network/graphql/schema.g.dart' as gql;
import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/shared/domain/failure.dart';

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
      throw LucentFailureException(
        LucentFailure.network(
          message: '$operation returned null body',
          networkErrorCode: NetworkErrorCode.emptyResponse,
        ),
      );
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
        gql.Kind20.builtin => PluginDirectoryResponseItemsKindEnum.builtin,
        gql.Kind20.declarative =>
          PluginDirectoryResponseItemsKindEnum.declarative,
        gql.Kind20.server => PluginDirectoryResponseItemsKindEnum.server,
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
    );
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
