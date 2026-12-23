import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/graphql/gateway.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/settings/data/datasources/plugins_remote.dart';
import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/features/settings/domain/repositories/plugins.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'plugins.g.dart';

@riverpod
PluginsRepository pluginsRepository(Ref ref) {
  return LucentPluginsRepository(
    dataSource: PluginsRemoteDataSource(
      api: ref.watch(lucentClientProvider).plugins,
      graphql: GraphqlGateway(dio: ref.watch(lucentDioClientProvider).dio),
    ),
  );
}

/// Lucent-backed [PluginsRepository].
class LucentPluginsRepository implements PluginsRepository {
  LucentPluginsRepository({required this.dataSource});

  final PluginsRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<PluginDirectoryItem>> listDirectory({
    required String appVersion,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listDirectory(appVersion: appVersion);
      return dto.items.map(_mapDirectoryItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<PluginInstallState>> listInstalls() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listInstalls();
      return dto.items.map(_mapInstallListItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, PluginInstallState> saveInstall({
    required String pluginId,
    required String version,
    required bool enabled,
    int? ifVersion,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.saveInstall(
        pluginId: pluginId,
        request: lucent.SavePluginInstallRequest(
          version: version,
          enabled: enabled,
          ifVersion: ifVersion,
        ),
      );
      return _mapInstallResponse(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }
}

PluginDirectoryItem _mapDirectoryItem(
  lucent.PluginDirectoryResponseItems item,
) {
  return PluginDirectoryItem(
    id: item.id,
    name: Map<String, String>.from(item.name),
    description: item.description == null
        ? null
        : Map<String, String>.from(item.description!),
    publisher: item.publisher,
    tier: switch (item.tier) {
      lucent.PluginDirectoryResponseItemsTierEnum.official =>
        PluginTier.official,
      lucent.PluginDirectoryResponseItemsTierEnum.community =>
        PluginTier.community,
      lucent.PluginDirectoryResponseItemsTierEnum.private => PluginTier.private,
      lucent.PluginDirectoryResponseItemsTierEnum.unknownDefaultOpenApi =>
        PluginTier.unknown,
    },
    kind: switch (item.kind) {
      lucent.PluginDirectoryResponseItemsKindEnum.builtin => PluginKind.builtin,
      lucent.PluginDirectoryResponseItemsKindEnum.declarative =>
        PluginKind.declarative,
      lucent.PluginDirectoryResponseItemsKindEnum.server => PluginKind.server,
      lucent.PluginDirectoryResponseItemsKindEnum.unknownDefaultOpenApi =>
        PluginKind.unknown,
    },
    version: item.version,
    minAppVersion: item.minAppVersion,
    pluginApi: item.pluginApi,
    path: item.path,
    permissions: item.permissions
        .map(
          (permission) => PluginPermission(
            scope: permission.scope,
            reason: permission.reason,
            resources: List<String>.from(permission.resources ?? const []),
          ),
        )
        .toList(growable: false),
    removable: item.removable,
    safetyCritical: item.safetyCritical,
    defaultEnabled: item.defaultEnabled,
  );
}

PluginInstallState _mapInstallResponse(lucent.PluginInstallResponse item) {
  return PluginInstallState(
    pluginId: item.pluginId,
    version: item.version,
    enabled: item.enabled,
    revision: item.revision,
    updatedAt: parseDateTimeOrEpoch(item.updatedAt),
  );
}

PluginInstallState _mapInstallListItem(
  lucent.PluginInstallListResponseItems item,
) {
  return PluginInstallState(
    pluginId: item.pluginId,
    version: item.version,
    enabled: item.enabled,
    revision: item.revision,
    updatedAt: parseDateTimeOrEpoch(item.updatedAt),
  );
}
