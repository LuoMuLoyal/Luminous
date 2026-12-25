import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/connectors/domain/entities/connector.dart';
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_connector_sync.dart';
import 'package:luminous/shared/domain/failure.dart';

class _FakeConnectorsRepository implements ConnectorsRepository {
  final List<ConnectorSummary> installed = [];
  final List<ConnectorRemoteDraft> created = [];
  final List<(String id, bool? enabled)> updates = [];

  @override
  TaskEither<LucentFailure, List<ConnectorSummary>> listInstalled() {
    return TaskEither.right(List.unmodifiable(installed));
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> createRemote(
    ConnectorRemoteDraft draft,
  ) {
    created.add(draft);
    final summary = ConnectorSummary(
      id: 'conn-${draft.slug}',
      slug: draft.slug ?? 'unknown',
      displayName: draft.displayName,
      url: draft.url,
      authMode: draft.authMode,
      transport: draft.transport,
      enabled: true,
      requireConfirm: false,
      toolAllowList: null,
      toolDenyList: null,
      timeoutMs: 10_000,
      hasCredential: false,
      status: ConnectorStatus.needsAuth,
      lastError: null,
      lastProbedAt: null,
    );
    installed.add(summary);
    return TaskEither.right(summary);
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
    updates.add((connectorId, enabled));
    final index = installed.indexWhere((item) => item.id == connectorId);
    final current = installed[index];
    final next = ConnectorSummary(
      id: current.id,
      slug: current.slug,
      displayName: displayName ?? current.displayName,
      url: url ?? current.url,
      authMode: current.authMode,
      transport: transport ?? current.transport,
      enabled: enabled ?? current.enabled,
      requireConfirm: requireConfirm ?? current.requireConfirm,
      toolAllowList: toolAllowList ?? current.toolAllowList,
      toolDenyList: toolDenyList ?? current.toolDenyList,
      timeoutMs: timeoutMs ?? current.timeoutMs,
      hasCredential: current.hasCredential,
      status: current.status,
      lastError: current.lastError,
      lastProbedAt: current.lastProbedAt,
    );
    installed[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> getById(String connectorId) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, List<ConnectorCatalogItem>> listCatalog() {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, ConnectorSummary> installFromCatalog({
    required String catalogId,
    String? token,
  }) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, ConnectorImportResult> importMcpServers(
    Map<String, dynamic> mcpServers,
  ) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, List<ConnectorTool>> listTools(String connectorId) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, List<ConnectorTool>> refreshTools(
    String connectorId,
  ) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, ConnectorProbeResult> probe(String connectorId) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, Unit> uninstall(String connectorId) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, ConnectorOAuthStart> startOAuth({
    required String connectorId,
    required String callbackUri,
  }) {
    throw UnimplementedError();
  }

  @override
  TaskEither<LucentFailure, Unit> completeOAuth({
    required String code,
    required String state,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const directory = PluginDirectoryItem(
    id: OfficialPluginIds.notesConnector,
    name: {'en-US': 'Notes MCP preset'},
    description: null,
    publisher: 'luminous',
    tier: PluginTier.official,
    kind: PluginKind.declarative,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/luminous.notes-connector/',
    permissions: [],
    removable: true,
    safetyCritical: false,
    defaultEnabled: false,
  );

  test('loadPluginConnectorContributions parses preset from assets', () async {
    final contributions = await loadPluginConnectorContributions(
      pluginId: OfficialPluginIds.notesConnector,
      pluginRootPath: 'plugins/luminous.notes-connector/',
    );
    expect(contributions, hasLength(1));
    expect(contributions.single.draft.slug, 'notes');
    expect(contributions.single.draft.authMode, ConnectorAuthMode.oauth);
    expect(contributions.single.draft.url, 'https://mcp.example.com/notes');
  });

  test(
    'syncPluginConnectorContributions creates on enable and disables',
    () async {
      final connectors = _FakeConnectorsRepository();

      await syncPluginConnectorContributions(
        directory: directory,
        enabled: true,
        connectors: connectors,
      );
      expect(connectors.created, hasLength(1));
      expect(connectors.installed.single.enabled, isTrue);

      await syncPluginConnectorContributions(
        directory: directory,
        enabled: false,
        connectors: connectors,
      );
      expect(connectors.updates, [(connectors.installed.single.id, false)]);
      expect(connectors.installed.single.enabled, isFalse);
    },
  );
}
