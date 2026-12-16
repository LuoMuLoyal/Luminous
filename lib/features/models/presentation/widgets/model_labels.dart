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

String modelCapabilitySummary(ModelCapabilities capabilities) {
  final parts = <String>[
    capabilities.supportsImages ? 'text+image' : 'text',
    if (capabilities.toolUse) 'tools' else 'no-tools',
  ];
  return parts.join(' · ');
}

List<String> availableEffortsFor(AssistantModel? model) {
  if (model == null) return const <String>[];
  return model.thinking.efforts;
}
