import 'package:flutter/foundation.dart';

/// Readiness of an installed MCP connector.
enum ConnectorStatus { ready, unreachable, authExpired, unknown }

/// How the connector authenticates to its MCP server.
enum ConnectorAuthMode { none, token, oauth, unknown }

@immutable
class ConnectorSummary {
  const ConnectorSummary({
    required this.id,
    required this.slug,
    required this.displayName,
    required this.url,
    required this.authMode,
    required this.enabled,
    required this.status,
  });

  final String id;
  final String slug;
  final String displayName;
  final String url;
  final ConnectorAuthMode authMode;
  final bool enabled;
  final ConnectorStatus status;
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
