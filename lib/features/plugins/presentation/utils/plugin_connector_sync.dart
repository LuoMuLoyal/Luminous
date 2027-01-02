import 'package:luminous/features/connectors/domain/entities/connector.dart';
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/failure.dart';

/// One `contributes.connectors[]` preset resolved from a plugin's contributions.
class PluginConnectorContribution {
  const PluginConnectorContribution({
    required this.pluginId,
    required this.draft,
  });

  final String pluginId;
  final ConnectorRemoteDraft draft;
}

/// Loads connector presets declared in [directory]'s resolved contributions.
Future<List<PluginConnectorContribution>> loadPluginConnectorContributions({
  required PluginDirectoryItem directory,
}) async {
  return [
    for (final connector in directory.contributions.connectors)
      PluginConnectorContribution(
        pluginId: directory.id,
        draft: ConnectorRemoteDraft(
          slug: connector.slug,
          displayName: connector.displayName,
          url: connector.url,
          authMode: _authMode(connector.authMode),
          transport: _transport(connector.transport ?? 'streamableHttp'),
        ),
      ),
  ];
}

/// Creates / enables (or disables) connectors contributed by [directory].
///
/// Presets still require the user to supply credentials after enable
/// (`needs_auth` is expected for oauth/token presets).
Future<void> syncPluginConnectorContributions({
  required PluginDirectoryItem directory,
  required bool enabled,
  required ConnectorsRepository connectors,
}) async {
  final contributions = await loadPluginConnectorContributions(
    directory: directory,
  );
  if (contributions.isEmpty) return;

  final installedEither = await connectors.listInstalled().run();
  final installed = installedEither.fold(
    (LucentFailure _) => const <ConnectorSummary>[],
    (items) => items,
  );
  final bySlug = {for (final item in installed) item.slug: item};

  for (final contribution in contributions) {
    final slug = contribution.draft.slug;
    if (slug == null || slug.isEmpty) continue;
    final existing = bySlug[slug];
    if (enabled) {
      if (existing == null) {
        final result = await connectors.createRemote(contribution.draft).run();
        result.fold((_) {}, (_) {});
      } else if (!existing.enabled) {
        final result = await connectors
            .update(connectorId: existing.id, enabled: true)
            .run();
        result.fold((_) {}, (_) {});
      }
    } else if (existing != null && existing.enabled) {
      final result = await connectors
          .update(connectorId: existing.id, enabled: false)
          .run();
      result.fold((_) {}, (_) {});
    }
  }
}

ConnectorAuthMode _authMode(String raw) => switch (raw) {
  'token' => ConnectorAuthMode.token,
  'oauth' => ConnectorAuthMode.oauth,
  'none' => ConnectorAuthMode.none,
  _ => ConnectorAuthMode.unknown,
};

ConnectorTransport _transport(String raw) => switch (raw) {
  'sse' => ConnectorTransport.sse,
  'streamableHttp' => ConnectorTransport.streamableHttp,
  _ => ConnectorTransport.unknown,
};
