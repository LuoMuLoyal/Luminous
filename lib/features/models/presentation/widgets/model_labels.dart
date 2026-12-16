import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/l10n/app_localizations.dart';

String reasoningEffortLabel(AppLocalizations l10n, String? effort) {
  return switch (effort) {
    null => l10n.modelsThinkingDefault,
    'off' => l10n.modelsThinkingOff,
    'minimal' => l10n.modelsThinkingMinimal,
    'low' => l10n.modelsThinkingLow,
    'medium' => l10n.modelsThinkingMedium,
    'high' => l10n.modelsThinkingHigh,
    'xhigh' => l10n.modelsThinkingXhigh,
    'max' => l10n.modelsThinkingMax,
    _ => effort,
  };
}

String connectionStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'active' => l10n.modelsConnectionActive,
    'needs_reauth' || 'expired' => l10n.modelsConnectionNeedsReauth,
    'disconnected' => l10n.modelsConnectionDisconnected,
    _ => l10n.modelsConnectionUnavailable,
  };
}

String validationErrorLabel(AppLocalizations l10n, String key) {
  return switch (key) {
    'nameRequired' => l10n.modelsErrorNameRequired,
    'baseUrlRequired' => l10n.modelsErrorBaseUrlRequired,
    'baseUrlInvalid' => l10n.modelsErrorBaseUrlInvalid,
    'protocolRequired' => l10n.modelsErrorProtocolRequired,
    'apiKeyRequired' => l10n.modelsErrorApiKeyRequired,
    'authUnavailable' => l10n.modelsErrorAuthUnavailable,
    'wireModelIdRequired' => l10n.modelsErrorWireModelIdRequired,
    'modelNameRequired' => l10n.modelsErrorModelNameRequired,
    _ => key,
  };
}

String modelCapabilitySummary(
  AppLocalizations l10n,
  ModelCapabilities capabilities,
) {
  final input = capabilities.supportsImages
      ? l10n.modelsCapabilityTextImage
      : l10n.modelsCapabilityTextOnly;
  final tools = capabilities.toolUse
      ? l10n.modelsCapabilityTools
      : l10n.modelsCapabilityNoTools;
  return '$input · $tools';
}

/// User-facing protocol names for the protocol picker and summaries.
String modelProtocolLabel(String protocol) {
  return switch (protocol) {
    'openai-completions' => 'OpenAI Chat Completions',
    'openai-responses' => 'OpenAI Responses',
    'openai-codex-responses' => 'OpenAI Codex Responses',
    'azure-openai-responses' => 'Azure OpenAI Responses',
    'anthropic-messages' => 'Anthropic Messages',
    'google-generative-ai' => 'Google Gemini',
    'google-interactions' => 'Google Interactions',
    'google-vertex' => 'Google Vertex AI',
    'bedrock-converse-stream' => 'Amazon Bedrock',
    'mistral-conversations' => 'Mistral Conversations',
    'pi-messages' => 'Pi Messages',
    _ => protocol,
  };
}

/// Maps a probe classification to a short, user-readable reason instead of
/// exposing the raw backend code.
String modelProbeFailureLabel(AppLocalizations l10n, String? classification) {
  return switch (classification) {
    'auth_rejected' || 'auth_unavailable' => l10n.modelsTestFailureAuth,
    'rate_limited' => l10n.modelsTestFailureRateLimit,
    'model_or_endpoint_not_found' ||
    'endpoint_missing' => l10n.modelsTestFailureNotFound,
    'upstream_unavailable' => l10n.modelsTestFailureUpstream,
    'request_rejected' ||
    'bad_response' ||
    'response_too_large' => l10n.modelsTestFailureRejected,
    'endpoint_blocked' => l10n.modelsTestFailureBlocked,
    'timeout' => l10n.modelsTestFailureTimeout,
    'unreachable' ||
    'request_failed' ||
    'discovery_not_supported' => l10n.modelsTestFailureUnreachable,
    'credential_missing' => l10n.modelsTestFailureCredentialMissing,
    _ => l10n.modelsTestFailureGeneric,
  };
}

List<String> availableEffortsFor(AssistantModel? model) {
  if (model == null) return const <String>[];
  return model.thinking.efforts;
}
