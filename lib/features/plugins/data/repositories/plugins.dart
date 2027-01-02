import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/network/graphql/gateway.dart';
import 'package:luminous/core/network/wire_time.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_remote.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/repositories/plugins.dart';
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
    network: PluginNetworkDeclaration(
      allowedDomains: item.network.allowedDomains,
    ),
    contributions: _mapContributions(item.contributions),
    dependencies: PluginDependencyDeclaration(
      plugins: item.dependencies.plugins,
    ),
  );
}

PluginContributions _mapContributions(
  lucent.PluginDirectoryResponseItemsContributions contributions,
) {
  return PluginContributions(
    components: [
      for (final item in contributions.components)
        PluginComponentContribution(
          id: item.id,
          surfaces: item.surfaces ?? const [],
          sizes: [
            for (final size
                in item.sizes ??
                    const <
                      lucent.PluginDirectoryResponseItemsContributionsComponentsSizesEnum
                    >[])
              size.value,
          ],
          render: item.render == null
              ? null
              : Map<String, Object?>.from(item.render!),
          configSchema: item.configSchema,
          data: [
            for (final entry in item.data ?? const <Map<String, Object>>[])
              Map<String, Object?>.from(entry),
          ],
        ),
    ],
    layoutTemplates: [
      for (final item in contributions.layoutTemplates)
        PluginLayoutTemplateContribution(
          id: item.id,
          surface: item.surface,
          path: item.path,
          isDefault: item.isDefault ?? false,
        ),
    ],
    skills: [
      for (final item in contributions.skills)
        PluginSkillContribution(path: item.path),
    ],
    connectors: [
      for (final item in contributions.connectors)
        PluginConnectorContribution(
          slug: item.slug,
          displayName: item.displayName,
          url: item.url,
          authMode: item.authMode.value,
          transport: item.transport?.value,
        ),
    ],
    tools: [
      for (final item in contributions.tools)
        PluginToolContribution(
          name: item.name,
          description: item.description,
          inputSchema: Map<String, Object?>.from(item.inputSchema),
        ),
    ],
    rules: [
      for (final item in contributions.rules)
        PluginRuleContribution(
          id: item.id,
          path: item.path,
          ruleIds: item.ruleIds ?? const [],
        ),
    ],
    settings: [
      for (final entry in contributions.settings)
        PluginSettingContribution(
          key: entry.key,
          type: entry.type.value,
          title: entry.title,
          description: entry.description,
          defaultValue: entry.defaultValue,
          options: [
            for (final option
                in entry.options ??
                    const <
                      lucent.PluginDirectoryResponseItemsContributionsSettingsOptions
                    >[])
              PluginSettingOption(value: option.value, label: option.label),
          ],
        ),
    ],
    models: [
      for (final entry in contributions.models)
        Map<String, Object?>.from(entry),
    ],
    assets: [
      for (final entry in contributions.assets)
        PluginAssetContribution(
          id: entry.id,
          path: entry.path,
          kind: entry.kind,
          sha256: entry.sha256,
        ),
    ],
    tabs: [
      for (final entry in contributions.tabs)
        PluginTabContribution(
          id: entry.id,
          path: entry.path,
          title: entry.title,
          group: entry.group,
          icon: entry.icon,
          order: entry.order,
          defaultVisible: entry.defaultVisible ?? true,
          special: entry.special ?? false,
          public: entry.public ?? false,
        ),
    ],
    services: [
      for (final entry in contributions.services)
        PluginServiceContribution(
          id: entry.id,
          title: entry.title,
          description: entry.description,
        ),
    ],
    routes: [
      for (final entry in contributions.routes)
        PluginRouteContribution(
          id: entry.id,
          path: entry.path,
          title: entry.title,
          description: entry.description,
          component: entry.component,
          public: entry.public ?? false,
        ),
    ],
    actions: [
      for (final entry in contributions.actions)
        PluginActionContribution(
          id: entry.id,
          title: entry.title,
          description: entry.description,
        ),
    ],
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
