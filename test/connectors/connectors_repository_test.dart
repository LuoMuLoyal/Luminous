import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/connectors/data/datasources/connectors_remote.dart';
import 'package:luminous/features/connectors/data/repositories/connectors.dart';
import 'package:luminous/features/connectors/domain/entities/connector.dart';

import '../helpers/task_either.dart';

class _FakeConnectorsRemote extends ConnectorsRemoteDataSource {
  _FakeConnectorsRemote() : super(api: lucent.ConnectorsApi(Dio()));

  lucent.ConnectorListResponse? listResponse;
  lucent.ConnectorCatalogResponse? catalogResponse;
  lucent.ConnectorResponse? createResponse;
  lucent.ConnectorResponse? getResponse;
  lucent.ConnectorImportResponse? importResponse;
  lucent.ConnectorProbeResponse? probeResponse;
  lucent.UpdateConnectorRequest? lastUpdate;
  lucent.ConnectorToolsResponse? toolsResponse;
  String? lastDeletedId;
  lucent.StartConnectorOAuthRequest? lastStartOAuth;
  lucent.CompleteConnectorOAuthRequest? lastCompleteOAuth;

  @override
  Future<lucent.ConnectorListResponse> listInstalled({int? limit}) async {
    return listResponse ?? lucent.ConnectorListResponse(items: const []);
  }

  @override
  Future<lucent.ConnectorResponse> getById(String connectorId) async {
    return getResponse ?? createResponse!;
  }

  @override
  Future<lucent.ConnectorCatalogResponse> listCatalog() async {
    return catalogResponse ?? lucent.ConnectorCatalogResponse(items: const []);
  }

  @override
  Future<lucent.ConnectorResponse> create({
    required lucent.CreateConnectorRequest request,
  }) async {
    return createResponse!;
  }

  @override
  Future<lucent.ConnectorImportResponse> importServers({
    required lucent.ImportConnectorsRequest request,
  }) async {
    return importResponse ??
        lucent.ConnectorImportResponse(items: const [], rejected: const []);
  }

  @override
  Future<lucent.ConnectorResponse> update({
    required String connectorId,
    required lucent.UpdateConnectorRequest request,
  }) async {
    lastUpdate = request;
    return createResponse!;
  }

  @override
  Future<lucent.ConnectorToolsResponse> listTools(String connectorId) async {
    return toolsResponse ?? lucent.ConnectorToolsResponse(tools: const []);
  }

  @override
  Future<lucent.ConnectorResponse> refresh(String connectorId) async {
    return createResponse!;
  }

  @override
  Future<lucent.ConnectorProbeResponse> probe(String connectorId) async {
    return probeResponse!;
  }

  @override
  Future<void> delete(String connectorId) async {
    lastDeletedId = connectorId;
  }

  @override
  Future<lucent.ConnectorOAuthStartResponse> startOAuth({
    required lucent.StartConnectorOAuthRequest request,
  }) async {
    lastStartOAuth = request;
    return lucent.ConnectorOAuthStartResponse(
      authorizationUrl: 'https://example.com/oauth',
      state: 'state-1',
    );
  }

  @override
  Future<void> completeOAuth({
    required lucent.CompleteConnectorOAuthRequest request,
  }) async {
    lastCompleteOAuth = request;
  }
}

lucent.ConnectorResponse _response({
  String id = 'c1',
  String status = 'ready',
  String authMode = 'none',
}) {
  return lucent.ConnectorResponse(
    id: id,
    slug: 'github',
    displayName: 'GitHub',
    kind: lucent.ConnectorResponseKindEnum.mcp,
    transport: lucent.ConnectorResponseTransportEnum.streamableHttp,
    url: 'https://example.com/mcp',
    authMode: switch (authMode) {
      'oauth' => lucent.ConnectorResponseAuthModeEnum.oauth,
      'token' => lucent.ConnectorResponseAuthModeEnum.token,
      _ => lucent.ConnectorResponseAuthModeEnum.none,
    },
    enabled: true,
    toolAllowList: null,
    toolDenyList: null,
    requireConfirm: false,
    timeoutMs: 10_000,
    hasCredential: authMode != 'none',
    status: switch (status) {
      'unreachable' => lucent.ConnectorResponseStatusEnum.unreachable,
      'auth_expired' => lucent.ConnectorResponseStatusEnum.authExpired,
      'needs_auth' => lucent.ConnectorResponseStatusEnum.needsAuth,
      _ => lucent.ConnectorResponseStatusEnum.ready,
    },
    lastError: null,
    lastProbedAt: null,
    createdAt: '2026-12-13T00:00:00Z',
    updatedAt: '2026-12-13T00:00:00Z',
  );
}

lucent.ConnectorListResponseItems _item({
  String id = 'c1',
  String status = 'ready',
  String authMode = 'none',
}) {
  return lucent.ConnectorListResponseItems(
    id: id,
    slug: 'github',
    displayName: 'GitHub',
    kind: lucent.ConnectorListResponseItemsKindEnum.mcp,
    transport: lucent.ConnectorListResponseItemsTransportEnum.streamableHttp,
    url: 'https://example.com/mcp',
    authMode: switch (authMode) {
      'oauth' => lucent.ConnectorListResponseItemsAuthModeEnum.oauth,
      'token' => lucent.ConnectorListResponseItemsAuthModeEnum.token,
      _ => lucent.ConnectorListResponseItemsAuthModeEnum.none,
    },
    enabled: true,
    toolAllowList: null,
    toolDenyList: null,
    requireConfirm: false,
    timeoutMs: 10_000,
    hasCredential: authMode != 'none',
    status: switch (status) {
      'unreachable' => lucent.ConnectorListResponseItemsStatusEnum.unreachable,
      'auth_expired' => lucent.ConnectorListResponseItemsStatusEnum.authExpired,
      'needs_auth' => lucent.ConnectorListResponseItemsStatusEnum.needsAuth,
      _ => lucent.ConnectorListResponseItemsStatusEnum.ready,
    },
    lastError: null,
    lastProbedAt: null,
    createdAt: '2026-12-13T00:00:00Z',
    updatedAt: '2026-12-13T00:00:00Z',
  );
}

void main() {
  late _FakeConnectorsRemote remote;
  late LucentConnectorsRepository repository;

  setUp(() {
    remote = _FakeConnectorsRemote();
    repository = LucentConnectorsRepository(dataSource: remote);
  });

  test('listInstalled maps status and harness fields', () async {
    remote.listResponse = lucent.ConnectorListResponse(
      items: [_item(status: 'needs_auth', authMode: 'oauth')],
    );
    final items = await expectTaskRight(repository.listInstalled());
    expect(items, hasLength(1));
    expect(items.single.status, ConnectorStatus.needsAuth);
    expect(items.single.hasCredential, isTrue);
    expect(items.single.transport, ConnectorTransport.streamableHttp);
  });

  test('importMcpServers returns rejected entries', () async {
    remote.importResponse = lucent.ConnectorImportResponse(
      items: const [],
      rejected: [
        lucent.ConnectorImportResponseRejected(
          name: 'playwright',
          reason: 'Lucent only supports remote URL MCP servers.',
        ),
      ],
    );
    final result = await expectTaskRight(
      repository.importMcpServers({
        'playwright': {
          'command': 'npx',
          'args': ['-y', '@playwright/mcp'],
        },
      }),
    );
    expect(result.items, isEmpty);
    expect(result.rejected.single.name, 'playwright');
  });

  test('update patches enabled', () async {
    remote.createResponse = _response();
    await expectTaskRight(repository.update(connectorId: 'c1', enabled: false));
    expect(remote.lastUpdate?.enabled, isFalse);
  });

  test('probe maps connector view', () async {
    final connector = _response(status: 'unreachable');
    remote.probeResponse = lucent.ConnectorProbeResponse(
      ok: false,
      status: lucent.ConnectorProbeResponseStatusEnum.unreachable,
      toolCount: 0,
      error: 'down',
      toolsPreserved: true,
      connector: lucent.ConnectorProbeResponseConnector(
        id: connector.id,
        slug: connector.slug,
        displayName: connector.displayName,
        kind: lucent.ConnectorProbeResponseConnectorKindEnum.mcp,
        transport:
            lucent.ConnectorProbeResponseConnectorTransportEnum.streamableHttp,
        url: connector.url,
        authMode: lucent.ConnectorProbeResponseConnectorAuthModeEnum.none,
        enabled: true,
        toolAllowList: null,
        toolDenyList: null,
        requireConfirm: false,
        timeoutMs: 10_000,
        hasCredential: false,
        status: lucent.ConnectorProbeResponseConnectorStatusEnum.unreachable,
        lastError: 'down',
        lastProbedAt: '2026-12-13T01:00:00Z',
        createdAt: connector.createdAt,
        updatedAt: connector.updatedAt,
      ),
    );
    final result = await expectTaskRight(repository.probe('c1'));
    expect(result.ok, isFalse);
    expect(result.toolsPreserved, isTrue);
    expect(result.connector.status, ConnectorStatus.unreachable);
  });

  test('uninstall deletes by id', () async {
    await expectTaskRight(repository.uninstall('c1'));
    expect(remote.lastDeletedId, 'c1');
  });

  test('startOAuth forwards callbackUri', () async {
    final started = await expectTaskRight(
      repository.startOAuth(
        connectorId: 'c1',
        callbackUri: 'http://127.0.0.1:8765/oauth/connector',
      ),
    );
    expect(started.state, 'state-1');
    expect(remote.lastStartOAuth?.connectorId, 'c1');
  });
}
