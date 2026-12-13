import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/settings/data/datasources/connectors_remote.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';
import 'package:luminous/features/settings/domain/repositories/connectors.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectors.g.dart';

@riverpod
ConnectorsRepository connectorsRepository(Ref ref) {
  return LucentConnectorsRepository(
    dataSource: ConnectorsRemoteDataSource(
      api: ref.watch(lucentClientProvider).connectors,
    ),
  );
}

/// Lucent-backed [ConnectorsRepository].
class LucentConnectorsRepository implements ConnectorsRepository {
  LucentConnectorsRepository({required this.dataSource});

  final ConnectorsRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<ConnectorSummary>> listInstalled() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listInstalled();
      return dto.items.map(_mapSummary).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ConnectorCatalogItem>> listCatalog() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listCatalog();
      return dto.items.map(_mapCatalogItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> installFromCatalog({
    required String catalogId,
    String? token,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.create(
        request: lucent.CreateConnectorRequest(
          catalogId: catalogId,
          token: token,
        ),
      );
      return _mapResponse(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ConnectorSummary>> importMcpServers(
    Map<String, dynamic> mcpServers,
  ) {
    return TaskEither.tryCatch(() async {
      final mapped = <String, lucent.ImportConnectorsRequestMcpServersValue>{};
      for (final entry in mcpServers.entries) {
        final value = entry.value;
        if (value is! Map) {
          throw const FormatException('mcpServers values must be objects');
        }
        final url = value['url'];
        if (url is! String || url.trim().isEmpty) {
          throw FormatException('mcpServers.${entry.key} needs a url');
        }
        final headersRaw = value['headers'];
        Map<String, String>? headers;
        if (headersRaw is Map) {
          headers = <String, String>{
            for (final h in headersRaw.entries)
              h.key.toString(): h.value.toString(),
          };
        }
        final transportRaw = value['transport']?.toString();
        lucent.ImportConnectorsRequestMcpServersValueTransportEnum? transport;
        if (transportRaw == 'sse') {
          transport =
              lucent.ImportConnectorsRequestMcpServersValueTransportEnum.sse;
        } else if (transportRaw == 'streamable-http') {
          transport = lucent
              .ImportConnectorsRequestMcpServersValueTransportEnum
              .streamableHttp;
        }
        mapped[entry.key] = lucent.ImportConnectorsRequestMcpServersValue(
          url: url.trim(),
          headers: headers,
          transport: transport,
        );
      }
      final dto = await dataSource.importServers(
        request: lucent.ImportConnectorsRequest(mcpServers: mapped),
      );
      return dto.items.map(_mapSummary).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ConnectorTool>> listTools(String connectorId) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listTools(connectorId);
      return dto.tools.map(_mapTool).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, List<ConnectorTool>> refreshTools(
    String connectorId,
  ) {
    return TaskEither.tryCatch(() async {
      await dataSource.refresh(connectorId);
      final dto = await dataSource.listTools(connectorId);
      return dto.tools.map(_mapTool).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> uninstall(String connectorId) {
    return TaskEither.tryCatch(() async {
      await dataSource.delete(connectorId);
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ConnectorOAuthStart> startOAuth({
    required String connectorId,
    required String callbackUri,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.startOAuth(
        request: lucent.StartConnectorOAuthRequest(
          connectorId: connectorId,
          callbackUri: callbackUri,
        ),
      );
      return ConnectorOAuthStart(
        authorizationUrl: dto.authorizationUrl,
        state: dto.state,
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, Unit> completeOAuth({
    required String code,
    required String state,
  }) {
    return TaskEither.tryCatch(() async {
      await dataSource.completeOAuth(
        request: lucent.CompleteConnectorOAuthRequest(code: code, state: state),
      );
      return unit;
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  ConnectorSummary _mapSummary(lucent.ConnectorListResponseItems dto) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      enabled: dto.enabled,
      status: _mapStatus(dto.status.value),
    );
  }

  ConnectorSummary _mapResponse(lucent.ConnectorResponse dto) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      enabled: dto.enabled,
      status: _mapStatus(dto.status.value),
    );
  }

  ConnectorCatalogItem _mapCatalogItem(
    lucent.ConnectorCatalogResponseItems dto,
  ) {
    return ConnectorCatalogItem(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      description: dto.description,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
    );
  }

  ConnectorTool _mapTool(lucent.ConnectorToolsResponseTools dto) {
    return ConnectorTool(
      name: dto.name,
      description: dto.description,
      enabled: dto.enabled,
    );
  }

  ConnectorAuthMode _mapAuthMode(String raw) {
    return switch (raw) {
      'none' => ConnectorAuthMode.none,
      'token' => ConnectorAuthMode.token,
      'oauth' => ConnectorAuthMode.oauth,
      _ => ConnectorAuthMode.unknown,
    };
  }

  ConnectorStatus _mapStatus(String raw) {
    return switch (raw) {
      'ready' => ConnectorStatus.ready,
      'unreachable' => ConnectorStatus.unreachable,
      'auth_expired' => ConnectorStatus.authExpired,
      _ => ConnectorStatus.unknown,
    };
  }
}
