import 'package:flutter/foundation.dart';

/// Canonical reasoning efforts exposed by the backend contract.
const List<String> modelReasoningEfforts = <String>[
  'off',
  'minimal',
  'low',
  'medium',
  'high',
  'xhigh',
  'max',
];

const List<String> modelProtocols = <String>[
  'openai-completions',
  'openai-responses',
  'openai-codex-responses',
  'azure-openai-responses',
  'anthropic-messages',
  'google-generative-ai',
  'google-interactions',
  'google-vertex',
  'bedrock-converse-stream',
  'mistral-conversations',
  'pi-messages',
];

const List<String> modelInputModalities = <String>['text', 'image'];

@immutable
class ModelCapabilities {
  const ModelCapabilities({
    required this.input,
    required this.toolUse,
    required this.structuredOutput,
  });

  static const ModelCapabilities conservative = ModelCapabilities(
    input: <String>['text'],
    toolUse: false,
    structuredOutput: 'none',
  );

  final List<String> input;
  final bool toolUse;
  final String structuredOutput;

  bool get supportsImages => input.contains('image');
}

@immutable
class ModelThinkingLevel {
  const ModelThinkingLevel({required this.effort, required this.wire});

  final String effort;
  final String? wire;
}

@immutable
class ModelThinking {
  const ModelThinking({
    required this.supported,
    required this.defaultEffort,
    required this.levels,
  });

  static const ModelThinking unsupported = ModelThinking(
    supported: false,
    defaultEffort: null,
    levels: <ModelThinkingLevel>[],
  );

  final bool supported;
  final String? defaultEffort;
  final List<ModelThinkingLevel> levels;

  List<String> get efforts =>
      levels.map((level) => level.effort).toList(growable: false);

  bool supportsEffort(String? effort) =>
      effort == null || efforts.contains(effort);
}

@immutable
class ModelCatalogTemplateSummary {
  const ModelCatalogTemplateSummary({
    required this.key,
    required this.name,
    required this.defaultBaseUrl,
    required this.apiKey,
    required this.oauthName,
    required this.authMethods,
    required this.modelCount,
    required this.catalogVersion,
  });

  final String key;
  final String name;
  final String? defaultBaseUrl;
  final bool apiKey;
  final String? oauthName;
  final List<String> authMethods;
  final int modelCount;
  final String catalogVersion;

  bool get supportsOAuth => oauthName != null;
}

@immutable
class ModelCatalogEntry {
  const ModelCatalogEntry({
    required this.id,
    required this.name,
    required this.protocol,
    required this.capabilities,
    required this.thinking,
    required this.contextWindow,
    required this.maxOutputTokens,
  });

  final String id;
  final String name;
  final String protocol;
  final ModelCapabilities capabilities;
  final ModelThinking thinking;
  final int? contextWindow;
  final int? maxOutputTokens;
}

@immutable
class ModelCatalogAuthOption {
  const ModelCatalogAuthOption({
    required this.method,
    required this.label,
    required this.secretFields,
    required this.configFields,
  });

  final String method;
  final String label;
  final List<String> secretFields;
  final List<String> configFields;
}

@immutable
class ModelCatalogTemplate {
  const ModelCatalogTemplate({
    required this.summary,
    required this.authOptions,
    required this.configFields,
    required this.models,
  });

  final ModelCatalogTemplateSummary summary;
  final List<ModelCatalogAuthOption> authOptions;
  final List<String> configFields;
  final List<ModelCatalogEntry> models;
}

@immutable
class ModelCatalogPage {
  const ModelCatalogPage({required this.items, required this.nextCursor});

  final List<ModelCatalogTemplateSummary> items;
  final String? nextCursor;
}

@immutable
class AssistantModelConnection {
  const AssistantModelConnection({
    required this.id,
    required this.displayName,
    required this.authMethod,
    required this.status,
    required this.modelAllowList,
    required this.cloudConfig,
    required this.identitySummary,
    required this.credentialVersion,
    required this.hasCredential,
    required this.expiresAt,
    required this.lastVerifiedAt,
    required this.disconnectedAt,
  });

  final String id;
  final String displayName;
  final String authMethod;
  final String status;
  final List<String>? modelAllowList;
  final Map<String, String> cloudConfig;
  final String? identitySummary;
  final int credentialVersion;
  final bool hasCredential;
  final String? expiresAt;
  final String? lastVerifiedAt;
  final String? disconnectedAt;

  bool get isActive => status == 'active';
  bool get needsReauth => status == 'needs_reauth' || status == 'expired';
}

@immutable
class AssistantModelProvider {
  const AssistantModelProvider({
    required this.id,
    required this.templateKey,
    required this.templateVersion,
    required this.displayName,
    required this.protocol,
    required this.baseUrl,
    required this.config,
    required this.credentialHeaderNames,
    required this.configVersion,
    required this.connections,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? templateKey;
  final String? templateVersion;
  final String displayName;
  final String? protocol;
  final String? baseUrl;
  final Map<String, Object> config;
  final List<String> credentialHeaderNames;
  final int configVersion;
  final List<AssistantModelConnection> connections;
  final String createdAt;
  final String updatedAt;

  bool get isBuiltIn => templateKey != null;

  AssistantModelConnection? get primaryConnection =>
      connections.isEmpty ? null : connections.first;
}

@immutable
class AssistantModelProviderPage {
  const AssistantModelProviderPage({
    required this.items,
    required this.nextCursor,
  });

  final List<AssistantModelProvider> items;
  final String? nextCursor;
}

@immutable
class AssistantModel {
  const AssistantModel({
    required this.id,
    required this.providerId,
    required this.wireModelId,
    required this.displayName,
    required this.protocol,
    required this.capabilities,
    required this.thinking,
    required this.contextWindow,
    required this.maxOutputTokens,
    required this.templateModelId,
    required this.catalogVersion,
    required this.configVersion,
  });

  final String id;
  final String providerId;
  final String wireModelId;
  final String displayName;
  final String protocol;
  final ModelCapabilities capabilities;
  final ModelThinking thinking;
  final int? contextWindow;
  final int? maxOutputTokens;
  final String? templateModelId;
  final String? catalogVersion;
  final int configVersion;

  bool get supportsImages => capabilities.supportsImages;
}

@immutable
class AssistantModelPage {
  const AssistantModelPage({required this.items, required this.nextCursor});

  final List<AssistantModel> items;
  final String? nextCursor;
}

@immutable
class AssistantModelSelection {
  const AssistantModelSelection({
    required this.modelId,
    required this.reasoningEffort,
    required this.configVersion,
    required this.updatedAt,
  });

  static const AssistantModelSelection deploymentDefault =
      AssistantModelSelection(
        modelId: null,
        reasoningEffort: null,
        configVersion: null,
        updatedAt: null,
      );

  final String? modelId;
  final String? reasoningEffort;
  final int? configVersion;
  final String? updatedAt;

  bool get isDeploymentDefault => modelId == null;
}

@immutable
class AssistantModelTestResult {
  const AssistantModelTestResult({
    required this.ok,
    required this.classification,
    required this.latencyMs,
    required this.providerName,
    required this.modelId,
    required this.modelName,
  });

  final bool ok;
  final String classification;
  final int latencyMs;
  final String? providerName;
  final String? modelId;
  final String? modelName;
}

@immutable
class ModelProviderTestResult {
  const ModelProviderTestResult({
    required this.ok,
    required this.classification,
    required this.checked,
    required this.modelCount,
  });

  final bool ok;
  final String classification;
  final String checked;
  final int? modelCount;
}

@immutable
class DiscoveredModel {
  const DiscoveredModel({required this.id, required this.displayName});

  final String id;
  final String? displayName;
}

@immutable
class ModelDiscoveryResult {
  const ModelDiscoveryResult({
    required this.supported,
    required this.ok,
    required this.classification,
    required this.items,
    required this.nextCursor,
  });

  final bool supported;
  final bool ok;
  final String? classification;
  final List<DiscoveredModel> items;
  final String? nextCursor;
}

@immutable
class ModelProviderDraft {
  const ModelProviderDraft({
    required this.displayName,
    this.templateKey,
    this.templateModelIds = const <String>[],
    this.protocol,
    this.baseUrl,
    this.config = const <String, String>{},
    this.connection,
  });

  final String displayName;
  final String? templateKey;
  final List<String> templateModelIds;
  final String? protocol;
  final String? baseUrl;
  final Map<String, String> config;
  final ModelConnectionDraft? connection;
}

@immutable
class ModelConnectionDraft {
  const ModelConnectionDraft({
    required this.authMethod,
    this.displayName,
    this.apiKey,
    this.cloudConfig = const <String, String>{},
  });

  final String authMethod;
  final String? displayName;
  final String? apiKey;
  final Map<String, String> cloudConfig;
}

@immutable
class ModelDraft {
  const ModelDraft({
    required this.providerId,
    required this.wireModelId,
    required this.displayName,
    required this.protocol,
    this.templateModelId,
    this.capabilities,
    this.thinking,
    this.contextWindow,
    this.maxOutputTokens,
  });

  final String providerId;
  final String wireModelId;
  final String displayName;
  final String protocol;
  final String? templateModelId;
  final ModelCapabilities? capabilities;
  final ModelThinking? thinking;
  final int? contextWindow;
  final int? maxOutputTokens;
}

@immutable
class ModelDiscoveryDraft {
  const ModelDiscoveryDraft({
    required this.baseUrl,
    required this.protocol,
    this.apiKey,
    this.cursor,
  });

  final String baseUrl;
  final String protocol;
  final String? apiKey;
  final String? cursor;
}
