import 'package:flutter/foundation.dart';

/// Readiness of an installed MCP connector.
enum ConnectorStatus { ready, unreachable, authExpired, needsAuth, unknown }

/// How the connector authenticates to its MCP server.
enum ConnectorAuthMode { none, token, oauth, unknown }

/// Wire transport for a remote MCP connector.
enum ConnectorTransport { streamableHttp, sse, unknown }

@immutable
class ConnectorSummary {
  const ConnectorSummary({
    required this.id,
    required this.slug,
    required this.displayName,
    required this.url,
    required this.authMode,
    required this.transport,
    required this.enabled,
    required this.requireConfirm,
    required this.toolAllowList,
    required this.toolDenyList,
    required this.timeoutMs,
    required this.hasCredential,
    required this.status,
    required this.lastError,
    required this.lastProbedAt,
  });

  final String id;
  final String slug;
  final String displayName;
  final String url;
  final ConnectorAuthMode authMode;
  final ConnectorTransport transport;
  final bool enabled;
  final bool requireConfirm;
  final List<String>? toolAllowList;
  final List<String>? toolDenyList;
  final int? timeoutMs;
  final bool hasCredential;
  final ConnectorStatus status;
  final String? lastError;
  final String? lastProbedAt;
}

@immutable
class ConnectorCatalogItem {
  const ConnectorCatalogItem({
    required this.id,
    required this.slug,
    required this.displayName,
    required this.description,
    required this.url,
    required this.authMode,
  });

  final String id;
  final String slug;
  final String displayName;
  final String description;
  final String url;
  final ConnectorAuthMode authMode;
}

@immutable
class ConnectorTool {
  const ConnectorTool({
    required this.name,
    required this.description,
    required this.enabled,
  });

  final String name;
  final String description;
  final bool enabled;
}

@immutable
class ConnectorOAuthStart {
  const ConnectorOAuthStart({
    required this.authorizationUrl,
    required this.state,
  });

  final String authorizationUrl;
  final String state;
}

@immutable
class ConnectorImportRejection {
  const ConnectorImportRejection({required this.name, required this.reason});

  final String name;
  final String reason;
}

@immutable
class ConnectorImportResult {
  const ConnectorImportResult({required this.items, required this.rejected});

  final List<ConnectorSummary> items;
  final List<ConnectorImportRejection> rejected;
}

@immutable
class ConnectorProbeResult {
  const ConnectorProbeResult({
    required this.ok,
    required this.status,
    required this.toolCount,
    required this.error,
    required this.toolsPreserved,
    required this.connector,
  });

  final bool ok;
  final ConnectorStatus status;
  final int toolCount;
  final String? error;
  final bool toolsPreserved;
  final ConnectorSummary connector;
}

@immutable
class ConnectorRemoteDraft {
  const ConnectorRemoteDraft({
    required this.displayName,
    required this.url,
    this.slug,
    this.transport = ConnectorTransport.streamableHttp,
    this.authMode = ConnectorAuthMode.none,
    this.token,
  });

  final String? slug;
  final String displayName;
  final String url;
  final ConnectorTransport transport;
  final ConnectorAuthMode authMode;
  final String? token;
}
