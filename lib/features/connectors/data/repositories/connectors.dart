import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/connectors/data/datasources/connectors_remote.dart';
import 'package:luminous/features/connectors/domain/entities/connector.dart';
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectors.g.dart';

ConnectorsRepository createHostConnectorsRepository(
  Ref ref, {
  bool watch = true,
}) {
  final client = watch
      ? ref.watch(lucentClientProvider)
      : ref.read(lucentClientProvider);
  return LucentConnectorsRepository(
    dataSource: ConnectorsRemoteDataSource(api: client.connectors),
  );
}

@riverpod
ConnectorsRepository connectorsRepository(Ref ref) =>
    createHostConnectorsRepository(ref);

/// Lucent-backed [ConnectorsRepository].
class LucentConnectorsRepository implements ConnectorsRepository {
  LucentConnectorsRepository({required this.dataSource});

  final ConnectorsRemoteDataSource dataSource;

  @override
  TaskEither<LucentFailure, List<ConnectorSummary>> listInstalled() {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.listInstalled();
      return dto.items.map(_mapListItem).toList(growable: false);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> getById(String connectorId) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.getById(connectorId);
      return _mapResponse(dto);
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
  TaskEither<LucentFailure, ConnectorSummary> createRemote(
    ConnectorRemoteDraft draft,
  ) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.create(
        request: lucent.CreateConnectorRequest(
          slug: draft.slug,
          displayName: draft.displayName,
          url: draft.url,
          transport: _createTransport(draft.transport),
          authMode: _createAuthMode(draft.authMode),
          token: draft.token,
        ),
      );
      return _mapResponse(dto);
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ConnectorImportResult> importMcpServers(
    Map<String, dynamic> mcpServers,
  ) {
    return TaskEither.tryCatch(() async {
      final mapped = <String, lucent.ImportConnectorsRequestMcpServersValue>{};
      for (final entry in mcpServers.entries) {
        final value = entry.value;
        if (value is! Map) {
          throw const FormatException('mcpServers values must be objects');
        }
        mapped[entry.key] = _mapImportEntry(Map<Object?, Object?>.from(value));
      }
      final dto = await dataSource.importServers(
        request: lucent.ImportConnectorsRequest(mcpServers: mapped),
      );
      return ConnectorImportResult(
        items: dto.items.map(_mapImportItem).toList(growable: false),
        rejected: dto.rejected
            .map(
              (row) =>
                  ConnectorImportRejection(name: row.name, reason: row.reason),
            )
            .toList(growable: false),
      );
    }, (error, stackTrace) => LucentErrorMapper.fromObject(error));
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> update({
    required String connectorId,
    bool? enabled,
    bool? requireConfirm,
    List<String>? toolAllowList,
    List<String>? toolDenyList,
    String? displayName,
    String? url,
    ConnectorTransport? transport,
    int? timeoutMs,
    String? token,
  }) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.update(
        connectorId: connectorId,
        request: lucent.UpdateConnectorRequest(
          enabled: enabled,
          requireConfirm: requireConfirm,
          toolAllowList: toolAllowList,
          toolDenyList: toolDenyList,
          displayName: displayName,
          url: url,
          transport: transport == null ? null : _updateTransport(transport),
          timeoutMs: timeoutMs,
          token: token,
        ),
      );
      return _mapResponse(dto);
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
  TaskEither<LucentFailure, ConnectorProbeResult> probe(String connectorId) {
    return TaskEither.tryCatch(() async {
      final dto = await dataSource.probe(connectorId);
      return ConnectorProbeResult(
        ok: dto.ok,
        status: _mapStatus(dto.status.value),
        toolCount: dto.toolCount,
        error: dto.error,
        toolsPreserved: dto.toolsPreserved,
        connector: _mapProbeConnector(dto.connector),
      );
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

  lucent.ImportConnectorsRequestMcpServersValue _mapImportEntry(
    Map<Object?, Object?> value,
  ) {
    final url = value['url'];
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
    final typeRaw = value['type']?.toString();
    lucent.ImportConnectorsRequestMcpServersValueTypeEnum? type;
    if (typeRaw != null) {
      type = switch (typeRaw) {
        'http' => lucent.ImportConnectorsRequestMcpServersValueTypeEnum.http,
        'sse' => lucent.ImportConnectorsRequestMcpServersValueTypeEnum.sse,
        'streamable-http' =>
          lucent.ImportConnectorsRequestMcpServersValueTypeEnum.streamableHttp,
        'stdio' => lucent.ImportConnectorsRequestMcpServersValueTypeEnum.stdio,
        'local' => lucent.ImportConnectorsRequestMcpServersValueTypeEnum.local,
        'remote' =>
          lucent.ImportConnectorsRequestMcpServersValueTypeEnum.remote,
        _ => null,
      };
    }
    final command = value['command'];
    final argsRaw = value['args'];
    List<String>? args;
    if (argsRaw is List) {
      args = argsRaw.map((item) => item.toString()).toList(growable: false);
    }
    return lucent.ImportConnectorsRequestMcpServersValue(
      url: url is String ? url.trim() : null,
      headers: headers,
      transport: transport,
      type: type,
      command: command is String ? command : null,
      args: args,
    );
  }

  ConnectorSummary _mapListItem(lucent.ConnectorListResponseItems dto) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      transport: _mapTransport(dto.transport.value),
      enabled: dto.enabled,
      requireConfirm: dto.requireConfirm,
      toolAllowList: dto.toolAllowList,
      toolDenyList: dto.toolDenyList,
      timeoutMs: dto.timeoutMs,
      hasCredential: dto.hasCredential,
      status: _mapStatus(dto.status.value),
      lastError: dto.lastError,
      lastProbedAt: dto.lastProbedAt,
    );
  }

  ConnectorSummary _mapResponse(lucent.ConnectorResponse dto) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      transport: _mapTransport(dto.transport.value),
      enabled: dto.enabled,
      requireConfirm: dto.requireConfirm,
      toolAllowList: dto.toolAllowList,
      toolDenyList: dto.toolDenyList,
      timeoutMs: dto.timeoutMs,
      hasCredential: dto.hasCredential,
      status: _mapStatus(dto.status.value),
      lastError: dto.lastError,
      lastProbedAt: dto.lastProbedAt,
    );
  }

  ConnectorSummary _mapImportItem(lucent.ConnectorImportResponseItems dto) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      transport: _mapTransport(dto.transport.value),
      enabled: dto.enabled,
      requireConfirm: dto.requireConfirm,
      toolAllowList: dto.toolAllowList,
      toolDenyList: dto.toolDenyList,
      timeoutMs: dto.timeoutMs,
      hasCredential: dto.hasCredential,
      status: _mapStatus(dto.status.value),
      lastError: dto.lastError,
      lastProbedAt: dto.lastProbedAt,
    );
  }

  ConnectorSummary _mapProbeConnector(
    lucent.ConnectorProbeResponseConnector dto,
  ) {
    return ConnectorSummary(
      id: dto.id,
      slug: dto.slug,
      displayName: dto.displayName,
      url: dto.url,
      authMode: _mapAuthMode(dto.authMode.value),
      transport: _mapTransport(dto.transport.value),
      enabled: dto.enabled,
      requireConfirm: dto.requireConfirm,
      toolAllowList: dto.toolAllowList,
      toolDenyList: dto.toolDenyList,
      timeoutMs: dto.timeoutMs,
      hasCredential: dto.hasCredential,
      status: _mapStatus(dto.status.value),
      lastError: dto.lastError,
      lastProbedAt: dto.lastProbedAt,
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

  ConnectorTransport _mapTransport(String raw) {
    return switch (raw) {
      'streamable-http' => ConnectorTransport.streamableHttp,
      'sse' => ConnectorTransport.sse,
      _ => ConnectorTransport.unknown,
    };
  }

  ConnectorStatus _mapStatus(String raw) {
    return switch (raw) {
      'ready' => ConnectorStatus.ready,
      'unreachable' => ConnectorStatus.unreachable,
      'auth_expired' => ConnectorStatus.authExpired,
      'needs_auth' => ConnectorStatus.needsAuth,
      _ => ConnectorStatus.unknown,
    };
  }

  lucent.CreateConnectorRequestTransportEnum? _createTransport(
    ConnectorTransport transport,
  ) {
    return switch (transport) {
      ConnectorTransport.streamableHttp =>
        lucent.CreateConnectorRequestTransportEnum.streamableHttp,
      ConnectorTransport.sse => lucent.CreateConnectorRequestTransportEnum.sse,
      ConnectorTransport.unknown => null,
    };
  }

  lucent.CreateConnectorRequestAuthModeEnum _createAuthMode(
    ConnectorAuthMode authMode,
  ) {
    return switch (authMode) {
      ConnectorAuthMode.token =>
        lucent.CreateConnectorRequestAuthModeEnum.token,
      ConnectorAuthMode.oauth =>
        lucent.CreateConnectorRequestAuthModeEnum.oauth,
      _ => lucent.CreateConnectorRequestAuthModeEnum.none,
    };
  }

  lucent.UpdateConnectorRequestTransportEnum _updateTransport(
    ConnectorTransport transport,
  ) {
    return switch (transport) {
      ConnectorTransport.sse => lucent.UpdateConnectorRequestTransportEnum.sse,
      _ => lucent.UpdateConnectorRequestTransportEnum.streamableHttp,
    };
  }
}
