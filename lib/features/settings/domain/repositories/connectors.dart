import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/settings/domain/entities/connector.dart';
import 'package:luminous/shared/domain/failure.dart';

/// MCP connector management against Lucent `ConnectorsApi`.
abstract class ConnectorsRepository {
  TaskEither<LucentFailure, List<ConnectorSummary>> listInstalled();

  TaskEither<LucentFailure, List<ConnectorCatalogItem>> listCatalog();

  TaskEither<LucentFailure, ConnectorSummary> installFromCatalog({
    required String catalogId,
    String? token,
  });

  TaskEither<LucentFailure, List<ConnectorSummary>> importMcpServers(
    Map<String, dynamic> mcpServers,
  );

  TaskEither<LucentFailure, List<ConnectorTool>> listTools(String connectorId);

  TaskEither<LucentFailure, List<ConnectorTool>> refreshTools(
    String connectorId,
  );

  TaskEither<LucentFailure, Unit> uninstall(String connectorId);

  TaskEither<LucentFailure, ConnectorOAuthStart> startOAuth({
    required String connectorId,
    required String callbackUri,
  });

  TaskEither<LucentFailure, Unit> completeOAuth({
    required String code,
    required String state,
  });
}
