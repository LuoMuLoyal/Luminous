import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Server-owned configuration for assistant model providers, models and the
/// per-user selection. The server is the source of truth; the client keeps no
/// persistent copy and never persists credentials or draft secrets.
abstract interface class AssistantModelsRepository {
  TaskEither<LucentFailure, ModelCatalogPage> listCatalog({
    String? query,
    String? cursor,
    int? limit,
  });

  TaskEither<LucentFailure, ModelCatalogTemplate> getCatalogTemplate(
    String key,
  );

  TaskEither<LucentFailure, AssistantModelProviderPage> listProviders({
    String? cursor,
    int? limit,
  });

  TaskEither<LucentFailure, AssistantModelProvider> createProvider(
    ModelProviderDraft draft,
  );

  TaskEither<LucentFailure, AssistantModelProvider> updateProvider(
    String id, {
    String? displayName,
    String? protocol,
    String? baseUrl,
    Map<String, String>? config,
  });

  TaskEither<LucentFailure, void> deleteProvider(String id);

  TaskEither<LucentFailure, AssistantModelProvider> createConnection(
    String providerId,
    ModelConnectionDraft draft,
  );

  TaskEither<LucentFailure, void> deleteConnection(String connectionId);

  TaskEither<LucentFailure, AssistantModelPage> listConfiguredModels({
    String? cursor,
    int? limit,
  });

  TaskEither<LucentFailure, AssistantModel> createConfiguredModel(
    ModelDraft draft,
  );

  TaskEither<LucentFailure, AssistantModel> updateConfiguredModel(
    String id, {
    String? displayName,
    String? wireModelId,
    String? protocol,
    ModelCapabilities? capabilities,
    ModelThinking? thinking,
    int? contextWindow,
    int? maxOutputTokens,
  });

  TaskEither<LucentFailure, void> deleteConfiguredModel(String id);

  TaskEither<LucentFailure, ModelProviderTestResult> testProvider(String id);

  TaskEither<LucentFailure, AssistantModelTestResult> testConfiguredModel(
    String id,
  );

  TaskEither<LucentFailure, ModelDiscoveryResult> discoverModels(
    ModelDiscoveryDraft draft,
  );

  TaskEither<LucentFailure, AssistantModelSelection> getSelection();

  TaskEither<LucentFailure, AssistantModelSelection> putSelection({
    required String? modelId,
    required String? reasoningEffort,
  });
}
