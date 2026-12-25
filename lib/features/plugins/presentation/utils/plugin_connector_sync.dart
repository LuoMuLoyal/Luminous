import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:luminous/features/connectors/domain/entities/connector.dart';
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/failure.dart';

/// One `contributes.connectors[]` preset from a plugin manifest.
class PluginConnectorContribution {
  const PluginConnectorContribution({
    required this.pluginId,
    required this.draft,
  });

  final String pluginId;
  final ConnectorRemoteDraft draft;
}

/// Loads connector presets declared under a plugin's `contributes.connectors`.
Future<List<PluginConnectorContribution>> loadPluginConnectorContributions({
  required String pluginId,
  required String pluginRootPath,
  AssetBundle? bundle,
}) async {
  final assets = bundle ?? rootBundle;
  final root = _normalizeRoot(pluginRootPath);
  final manifestJson =
      jsonDecode(await assets.loadString('$root/plugin.json'))
          as Map<String, dynamic>;
  final contributes = manifestJson['contributes'] as Map<String, dynamic>?;
  final connectors = contributes?['connectors'] as List<dynamic>? ?? const [];
  if (connectors.isEmpty) return const [];

  return [
    for (final raw in connectors)
      PluginConnectorContribution(
        pluginId: pluginId,
        draft: ConnectorRemoteDraft(
          slug: (raw as Map<String, dynamic>)['slug'] as String?,
          displayName: raw['displayName'] as String,
          url: raw['url'] as String,
          authMode: _authMode('${raw['authMode']}'),
          transport: _transport('${raw['transport'] ?? 'streamableHttp'}'),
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
  AssetBundle? bundle,
}) async {
  List<PluginConnectorContribution> contributions;
  try {
    contributions = await loadPluginConnectorContributions(
      pluginId: directory.id,
      pluginRootPath: directory.path,
      bundle: bundle,
    );
  } on Object {
    return;
  }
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

String _normalizeRoot(String path) {
  if (path.endsWith('/')) return path.substring(0, path.length - 1);
  return path;
}
