import 'package:luminous/features/models/domain/entities/models.dart';

/// Keeps the previous effort only when the newly selected model declares it;
/// otherwise falls back to the model default (`null`).
String? resolveEffortAfterModelChange({
  required AssistantModel? model,
  required String? previousEffort,
}) {
  if (previousEffort == null) return null;
  if (model == null) return null;
  return model.thinking.supportsEffort(previousEffort) ? previousEffort : null;
}

/// Effective effort for a selection item: explicit effort when declared,
/// otherwise model default (null).
String? normalizeSelectionEffort({
  required AssistantModel? model,
  required String? effort,
}) {
  return resolveEffortAfterModelChange(model: model, previousEffort: effort);
}

/// Validates the built-in or custom provider form before saving. Returns a
/// stable error key (localized by the presentation layer) or null when valid.
String? validateProviderDraft(ModelProviderDraft draft) {
  if (draft.displayName.trim().isEmpty) return 'nameRequired';
  if (draft.templateKey == null) {
    final baseUrl = draft.baseUrl?.trim() ?? '';
    if (baseUrl.isEmpty) return 'baseUrlRequired';
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment) {
      return 'baseUrlInvalid';
    }
    if (draft.protocol == null || draft.protocol!.isEmpty) {
      return 'protocolRequired';
    }
  }
  final connection = draft.connection;
  if (connection != null) {
    if (connection.authMethod == 'api_key' &&
        (connection.apiKey == null || connection.apiKey!.trim().isEmpty)) {
      return 'apiKeyRequired';
    }
    if (connection.authMethod == 'oauth') {
      return 'authUnavailable';
    }
    if (connection.authMethod != 'none' && connection.authMethod != 'api_key') {
      return 'authUnavailable';
    }
  }
  return null;
}

String? validateModelDraft(ModelDraft draft) {
  if (draft.wireModelId.trim().isEmpty) return 'wireModelIdRequired';
  if (draft.displayName.trim().isEmpty) return 'modelNameRequired';
  if (draft.protocol.isEmpty) return 'protocolRequired';
  return null;
}
