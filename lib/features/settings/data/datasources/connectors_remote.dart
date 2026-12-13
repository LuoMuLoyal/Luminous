import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/core/network/contract/failure.dart';

/// Thin remote transport for MCP connectors.
class ConnectorsRemoteDataSource {
  ConnectorsRemoteDataSource({required this.api});

  final ConnectorsApi api;

  Future<ConnectorListResponse> listInstalled({int? limit}) async {
    final response = await api.listConnectors(limit: limit);
    return _require(response.data, 'listConnectors');
  }

  Future<ConnectorCatalogResponse> listCatalog() async {
    final response = await api.listConnectorCatalog();
    return _require(response.data, 'listConnectorCatalog');
  }

  Future<ConnectorResponse> create({
    required CreateConnectorRequest request,
  }) async {
    final response = await api.createConnector(createConnectorRequest: request);
    return _require(response.data, 'createConnector');
  }

  Future<ConnectorListResponse> importServers({
    required ImportConnectorsRequest request,
  }) async {
    final response = await api.importConnectors(
      importConnectorsRequest: request,
    );
    return _require(response.data, 'importConnectors');
  }

  Future<ConnectorToolsResponse> listTools(String connectorId) async {
    final response = await api.listConnectorTools(id: connectorId);
    return _require(response.data, 'listConnectorTools');
  }

  Future<ConnectorResponse> refresh(String connectorId) async {
    final response = await api.refreshConnector(id: connectorId);
    return _require(response.data, 'refreshConnector');
  }

  Future<void> delete(String connectorId) async {
    await api.deleteConnector(id: connectorId);
  }

  Future<ConnectorOAuthStartResponse> startOAuth({
    required StartConnectorOAuthRequest request,
  }) async {
    final response = await api.startConnectorOAuth(
      startConnectorOAuthRequest: request,
    );
    return _require(response.data, 'startConnectorOAuth');
  }

  Future<void> completeOAuth({
    required CompleteConnectorOAuthRequest request,
  }) async {
    await api.completeConnectorOAuth(completeConnectorOAuthRequest: request);
  }

  T _require<T>(T? data, String operation) {
    if (data == null) {
      throw LucentFailure.network(
        message: 'Empty response body ($operation)',
        networkErrorCode: NetworkErrorCode.emptyResponse,
      );
    }
    return data;
  }
}
