import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/settings/data/datasources/connectors_remote.dart';
import 'package:luminous/features/settings/data/repositories/connectors.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';

import '../helpers/task_either.dart';

class _FakeConnectorsRemote extends ConnectorsRemoteDataSource {
  _FakeConnectorsRemote() : super(api: lucent.ConnectorsApi(Dio()));

  lucent.ConnectorListResponse? listResponse;
  lucent.ConnectorCatalogResponse? catalogResponse;
  lucent.ConnectorResponse? createResponse;
  lucent.ConnectorToolsResponse? toolsResponse;
  String? lastDeletedId;
  lucent.StartConnectorOAuthRequest? lastStartOAuth;
  lucent.CompleteConnectorOAuthRequest? lastCompleteOAuth;

  @override
  Future<lucent.ConnectorListResponse> listInstalled({int? limit}) async {
    return listResponse ?? lucent.ConnectorListResponse(items: const []);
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
  Future<lucent.ConnectorToolsResponse> listTools(String connectorId) async {
    return toolsResponse ?? lucent.ConnectorToolsResponse(tools: const []);
  }

  @override
  Future<lucent.ConnectorResponse> refresh(String connectorId) async {
    return createResponse!;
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
    toolAllowList: const [],
    requireConfirm: false,
    status: switch (status) {
      'unreachable' => lucent.ConnectorListResponseItemsStatusEnum.unreachable,
      'auth_expired' => lucent.ConnectorListResponseItemsStatusEnum.authExpired,
      _ => lucent.ConnectorListResponseItemsStatusEnum.ready,
    },
    createdAt: '2026-12-13T00:00:00Z',
    updatedAt: '2026-12-13T00:00:00Z',
  );
}

void main() {
  group('LucentConnectorsRepository', () {
    test('maps installed list statuses', () async {
      final remote = _FakeConnectorsRemote()
        ..listResponse = lucent.ConnectorListResponse(
          items: [
            _item(),
            _item(id: 'c2', status: 'unreachable'),
            _item(id: 'c3', status: 'auth_expired', authMode: 'oauth'),
          ],
        );
      final repo = LucentConnectorsRepository(dataSource: remote);
      final items = await expectTaskRight(repo.listInstalled());
      expect(items, hasLength(3));
      expect(items[0].status, ConnectorStatus.ready);
      expect(items[1].status, ConnectorStatus.unreachable);
      expect(items[2].status, ConnectorStatus.authExpired);
      expect(items[2].authMode, ConnectorAuthMode.oauth);
    });

    test('maps catalog items', () async {
      final remote = _FakeConnectorsRemote()
        ..catalogResponse = lucent.ConnectorCatalogResponse(
          items: [
            lucent.ConnectorCatalogResponseItems(
              id: 'cat-1',
              slug: 'notion',
              displayName: 'Notion',
              description: 'Notion MCP',
              transport: lucent
                  .ConnectorCatalogResponseItemsTransportEnum
                  .streamableHttp,
              url: 'https://example.com/notion',
              authMode: lucent.ConnectorCatalogResponseItemsAuthModeEnum.oauth,
              tokenIn: lucent.ConnectorCatalogResponseItemsTokenInEnum.header,
              tokenName: 'Authorization',
            ),
          ],
        );
      final repo = LucentConnectorsRepository(dataSource: remote);
      final items = await expectTaskRight(repo.listCatalog());
      expect(items.single.slug, 'notion');
      expect(items.single.authMode, ConnectorAuthMode.oauth);
    });

    test('uninstall deletes by id', () async {
      final remote = _FakeConnectorsRemote();
      final repo = LucentConnectorsRepository(dataSource: remote);
      await expectTaskRight(repo.uninstall('c1'));
      expect(remote.lastDeletedId, 'c1');
    });

    test('startOAuth and completeOAuth forward payload', () async {
      final remote = _FakeConnectorsRemote();
      final repo = LucentConnectorsRepository(dataSource: remote);
      final started = await expectTaskRight(
        repo.startOAuth(
          connectorId: 'c1',
          callbackUri: 'http://127.0.0.1:8765/oauth/connector',
        ),
      );
      expect(started.authorizationUrl, 'https://example.com/oauth');
      expect(started.state, 'state-1');
      expect(remote.lastStartOAuth?.connectorId, 'c1');
      await expectTaskRight(
        repo.completeOAuth(code: 'code-1', state: 'state-1'),
      );
      expect(remote.lastCompleteOAuth?.code, 'code-1');
      expect(remote.lastCompleteOAuth?.state, 'state-1');
    });
  });
}
