import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/domain/repositories/models.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lucent.g.dart';

@riverpod
AssistantModelsRepository assistantModelsRepository(Ref ref) {
  return LucentAssistantModelsRepository(
    api: ref.watch(lucentClientProvider).userModels,
  );
}

/// Lucent-backed model configuration repository.
///
/// The server is the source of truth; no provider, model, selection or draft
/// secret is cached locally. Every expected failure is mapped through
/// [LucentErrorMapper].
class LucentAssistantModelsRepository implements AssistantModelsRepository {
  LucentAssistantModelsRepository({required this.api});

  final lucent.UserModelsApi api;

  @override
  TaskEither<LucentFailure, ModelCatalogPage> listCatalog({
    String? query,
    String? cursor,
    int? limit,
  }) {
    return _guard(() async {
      final response = await api.listModelCatalogTemplates(
        q: query,
        cursor: cursor,
        limit: limit,
      );
      final dto = _requireData(response.data, 'listModelCatalogTemplates');
      return ModelCatalogPage(
        items: dto.items.map(_mapCatalogSummary).toList(growable: false),
        nextCursor: dto.nextCursor,
      );
    });
  }

  @override
  TaskEither<LucentFailure, ModelCatalogTemplate> getCatalogTemplate(
    String key,
  ) {
    return _guard(() async {
      final response = await api.getModelCatalogTemplate(key: key);
      final dto = _requireData(response.data, 'getModelCatalogTemplate');
      return ModelCatalogTemplate(
        summary: ModelCatalogTemplateSummary(
          key: dto.key,
          name: dto.name,
          defaultBaseUrl: dto.defaultBaseUrl,
          apiKey: dto.apiKey,
          oauthName: dto.oauth?.loginLabel ?? dto.oauth?.name,
          authMethods: _enumValues(dto.authMethods),
          modelCount: dto.modelCount,
          catalogVersion: dto.catalogVersion,
        ),
        authOptions: dto.authOptions
            .map(
              (option) => ModelCatalogAuthOption(
                method: option.method.value,
                label: option.label,
                secretFields: option.secretFields,
                configFields: option.configFields,
              ),
            )
            .toList(growable: false),
        configFields: dto.configFields,
        models: dto.models
            .map(
              (model) => ModelCatalogEntry(
                id: model.id,
                name: model.name,
                protocol: model.protocol.value,
                capabilities: _mapCapabilityFields(
                  _enumValues(model.capabilities.input),
                  model.capabilities.toolUse,
                  model.capabilities.structuredOutput.value,
                ),
                thinking: _mapThinkingFields(
                  model.thinking.supported,
                  model.thinking.defaultEffort?.value,
                  model.thinking.levels
                      .map(
                        (level) => ModelThinkingLevel(
                          effort: level.effort.value,
                          wire: level.wire,
                        ),
                      )
                      .toList(growable: false),
                ),
                contextWindow: model.contextWindow,
                maxOutputTokens: model.maxOutputTokens,
              ),
            )
            .toList(growable: false),
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelProviderPage> listProviders({
    String? cursor,
    int? limit,
  }) {
    return _guard(() async {
      final response = await api.listModelProviders(
        cursor: cursor,
        limit: limit,
      );
      final dto = _requireData(response.data, 'listModelProviders');
      return AssistantModelProviderPage(
        items: dto.items
            .map((item) => _mapProvider(item.toJson()))
            .toList(growable: false),
        nextCursor: dto.nextCursor,
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> createProvider(
    ModelProviderDraft draft,
  ) {
    return _guard(() async {
      final response = await api.createModelProvider(
        createModelProviderRequest: lucent.CreateModelProviderRequest.fromJson(
          <String, dynamic>{
            if (draft.templateKey != null) 'templateKey': draft.templateKey,
            'displayName': draft.displayName,
            if (draft.protocol != null) 'protocol': draft.protocol,
            if (draft.baseUrl != null) 'baseUrl': draft.baseUrl,
            if (draft.config.isNotEmpty) 'config': draft.config,
            if (draft.templateKey != null && draft.templateModelIds.isNotEmpty)
              'models': draft.templateModelIds
                  .map(
                    (id) => <String, dynamic>{
                      'wireModelId': id,
                      'templateModelId': id,
                    },
                  )
                  .toList(growable: false),
            if (draft.connection != null)
              'connection': _connectionJson(draft.connection!),
          },
        ),
      );
      return _mapProvider(
        _requireData(response.data, 'createModelProvider').toJson(),
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> updateProvider(
    String id, {
    String? displayName,
    String? protocol,
    String? baseUrl,
    Map<String, String>? config,
  }) {
    return _guard(() async {
      final response = await api.updateModelProvider(
        id: id,
        updateModelProviderRequest:
            lucent.UpdateModelProviderRequest.fromJson(<String, dynamic>{
              'displayName': ?displayName,
              'protocol': ?protocol,
              'baseUrl': ?baseUrl,
              'config': ?config,
            }),
      );
      return _mapProvider(
        _requireData(response.data, 'updateModelProvider').toJson(),
      );
    });
  }

  @override
  TaskEither<LucentFailure, void> deleteProvider(String id) {
    return _guard(() async {
      await api.deleteModelProvider(id: id);
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> createConnection(
    String providerId,
    ModelConnectionDraft draft,
  ) {
    return _guard(() async {
      final response = await api.createModelConnection(
        id: providerId,
        createModelConnectionRequest: lucent
            .CreateModelConnectionRequest.fromJson(_connectionJson(draft)),
      );
      return _mapProvider(
        _requireData(response.data, 'createModelConnection').toJson(),
      );
    });
  }

  @override
  TaskEither<LucentFailure, void> deleteConnection(String connectionId) {
    return _guard(() async {
      await api.deleteModelConnection(id: connectionId);
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelPage> listConfiguredModels({
    String? cursor,
    int? limit,
  }) {
    return _guard(() async {
      final response = await api.listConfiguredModels(
        cursor: cursor,
        limit: limit,
      );
      final dto = _requireData(response.data, 'listConfiguredModels');
      return AssistantModelPage(
        items: dto.items
            .map((item) => _mapModel(item.toJson()))
            .toList(growable: false),
        nextCursor: dto.nextCursor,
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModel> createConfiguredModel(
    ModelDraft draft,
  ) {
    return _guard(() async {
      final response = await api.createConfiguredModel(
        createConfiguredModelRequest:
            lucent.CreateConfiguredModelRequest.fromJson(<String, dynamic>{
              'providerId': draft.providerId,
              'wireModelId': draft.wireModelId,
              'displayName': draft.displayName,
              'protocol': draft.protocol,
              if (draft.templateModelId != null)
                'templateModelId': draft.templateModelId,
              if (draft.capabilities != null)
                'capabilities': _capabilityJson(draft.capabilities!),
              if (draft.thinking != null)
                'thinking': _thinkingJson(draft.thinking!),
              if (draft.contextWindow != null)
                'contextWindow': draft.contextWindow,
              if (draft.maxOutputTokens != null)
                'maxOutputTokens': draft.maxOutputTokens,
            }),
      );
      return _mapModel(
        _requireData(response.data, 'createConfiguredModel').toJson(),
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModel> updateConfiguredModel(
    String id, {
    String? displayName,
    String? wireModelId,
    String? protocol,
    ModelCapabilities? capabilities,
    ModelThinking? thinking,
    int? contextWindow,
    int? maxOutputTokens,
  }) {
    return _guard(() async {
      final response = await api.updateConfiguredModel(
        id: id,
        updateConfiguredModelRequest:
            lucent.UpdateConfiguredModelRequest.fromJson(<String, dynamic>{
              'displayName': ?displayName,
              'wireModelId': ?wireModelId,
              'protocol': ?protocol,
              'capabilities': ?capabilities == null
                  ? null
                  : _capabilityJson(capabilities),
              'thinking': ?thinking == null ? null : _thinkingJson(thinking),
              'contextWindow': ?contextWindow,
              'maxOutputTokens': ?maxOutputTokens,
            }),
      );
      return _mapModel(
        _requireData(response.data, 'updateConfiguredModel').toJson(),
      );
    });
  }

  @override
  TaskEither<LucentFailure, void> deleteConfiguredModel(String id) {
    return _guard(() async {
      await api.deleteConfiguredModel(id: id);
    });
  }

  @override
  TaskEither<LucentFailure, ModelProviderTestResult> testProvider(String id) {
    return _guard(() async {
      final response = await api.testModelProvider(id: id);
      final dto = _requireData(response.data, 'testModelProvider');
      return ModelProviderTestResult(
        ok: dto.ok,
        classification: dto.classification,
        checked: dto.checked.value,
        modelCount: dto.modelCount,
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelTestResult> testConfiguredModel(
    String id,
  ) {
    return _guard(() async {
      final response = await api.testConfiguredModel(id: id);
      final dto = _requireData(response.data, 'testConfiguredModel');
      return AssistantModelTestResult(
        ok: dto.ok,
        classification: dto.classification,
        latencyMs: dto.latencyMs,
        providerName: dto.providerName,
        modelId: dto.modelId,
        modelName: dto.modelName,
      );
    });
  }

  @override
  TaskEither<LucentFailure, ModelDiscoveryResult> discoverModels(
    ModelDiscoveryDraft draft,
  ) {
    return _guard(() async {
      final response = await api.discoverModels(
        discoverModelsRequest:
            lucent.DiscoverModelsRequest.fromJson(<String, dynamic>{
              'baseUrl': draft.baseUrl,
              'protocol': draft.protocol,
              if (draft.apiKey != null && draft.apiKey!.isNotEmpty)
                'apiKey': draft.apiKey,
              if (draft.cursor != null) 'cursor': draft.cursor,
            }),
      );
      final dto = _requireData(response.data, 'discoverModels');
      return ModelDiscoveryResult(
        supported: dto.supported,
        ok: dto.ok,
        classification: dto.classification,
        items: dto.items
            .map(
              (item) =>
                  DiscoveredModel(id: item.id, displayName: item.displayName),
            )
            .toList(growable: false),
        nextCursor: dto.nextCursor,
      );
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelSelection> getSelection() {
    return _guard(() async {
      final response = await api.getModelSelection();
      return _mapSelection(_requireData(response.data, 'getModelSelection'));
    });
  }

  @override
  TaskEither<LucentFailure, AssistantModelSelection> putSelection({
    required String? modelId,
    required String? reasoningEffort,
  }) {
    return _guard(() async {
      final response = await api.putModelSelection(
        putModelSelectionRequest: lucent.PutModelSelectionRequest.fromJson(
          <String, dynamic>{
            'modelId': modelId,
            'reasoningEffort': reasoningEffort,
          },
        ),
      );
      return _mapSelection(_requireData(response.data, 'putModelSelection'));
    });
  }

  // ─── helpers ─────────────────────────────────────────────────────────────

  TaskEither<LucentFailure, T> _guard<T>(Future<T> Function() run) {
    return TaskEither.tryCatch(
      run,
      (error, stackTrace) => LucentErrorMapper.fromObject(error),
    );
  }

  T _requireData<T>(T? data, String operation) {
    if (data == null) {
      throw const FormatException('Empty response body');
    }
    return data;
  }

  Map<String, dynamic> _connectionJson(ModelConnectionDraft draft) {
    return <String, dynamic>{
      if (draft.displayName != null && draft.displayName!.isNotEmpty)
        'displayName': draft.displayName,
      'authMethod': draft.authMethod,
      if (draft.cloudConfig.isNotEmpty) 'cloudConfig': draft.cloudConfig,
      if (draft.authMethod == 'api_key' &&
          draft.apiKey != null &&
          draft.apiKey!.isNotEmpty)
        'credential': <String, dynamic>{'apiKey': draft.apiKey},
    };
  }

  Map<String, dynamic> _capabilityJson(ModelCapabilities capabilities) {
    return <String, dynamic>{
      'input': capabilities.input,
      'toolUse': capabilities.toolUse,
      'structuredOutput': capabilities.structuredOutput,
    };
  }

  Map<String, dynamic> _thinkingJson(ModelThinking thinking) {
    return <String, dynamic>{
      'supported': thinking.supported,
      'defaultEffort': thinking.defaultEffort,
      'levels': thinking.levels
          .map(
            (level) => <String, dynamic>{
              'effort': level.effort,
              'wire': level.wire,
            },
          )
          .toList(growable: false),
    };
  }

  ModelCatalogTemplateSummary _mapCatalogSummary(
    lucent.ModelCatalogListResponseItems dto,
  ) {
    return ModelCatalogTemplateSummary(
      key: dto.key,
      name: dto.name,
      defaultBaseUrl: dto.defaultBaseUrl,
      apiKey: dto.apiKey,
      oauthName: dto.oauth?.loginLabel ?? dto.oauth?.name,
      authMethods: _enumValues(dto.authMethods),
      modelCount: dto.modelCount,
      catalogVersion: dto.catalogVersion,
    );
  }

  AssistantModelProvider _mapProvider(Map<String, dynamic> json) {
    final dto = lucent.ModelProviderResponse.fromJson(json);
    return AssistantModelProvider(
      id: dto.id,
      templateKey: dto.templateKey,
      templateVersion: dto.templateVersion,
      displayName: dto.displayName,
      protocol: dto.protocol?.value,
      baseUrl: dto.baseUrl,
      config: Map<String, Object>.from(dto.config),
      credentialHeaderNames: dto.credentialHeaderNames,
      configVersion: dto.configVersion,
      connections: dto.connections
          .map(
            (connection) => AssistantModelConnection(
              id: connection.id,
              displayName: connection.displayName,
              authMethod: connection.authMethod.value,
              status: connection.status.value,
              modelAllowList: connection.modelAllowList,
              cloudConfig: Map<String, String>.from(connection.cloudConfig),
              identitySummary: connection.identitySummary,
              credentialVersion: connection.credentialVersion,
              hasCredential: connection.hasCredential,
              expiresAt: connection.expiresAt,
              lastVerifiedAt: connection.lastVerifiedAt,
              disconnectedAt: connection.disconnectedAt,
            ),
          )
          .toList(growable: false),
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
    );
  }

  AssistantModel _mapModel(Map<String, dynamic> json) {
    final dto = lucent.ConfiguredModelResponse.fromJson(json);
    final capabilities = dto.capabilities;
    final thinking = dto.thinking;
    return AssistantModel(
      id: dto.id,
      providerId: dto.providerId,
      wireModelId: dto.wireModelId,
      displayName: dto.displayName,
      protocol: dto.protocol.value,
      capabilities: _mapCapabilityFields(
        capabilities.input.map((value) => value.value).toList(growable: false),
        capabilities.toolUse,
        capabilities.structuredOutput.value,
      ),
      thinking: _mapThinkingFields(
        thinking.supported,
        thinking.defaultEffort?.value,
        thinking.levels
            .map(
              (level) => ModelThinkingLevel(
                effort: level.effort.value,
                wire: level.wire,
              ),
            )
            .toList(growable: false),
      ),
      contextWindow: dto.contextWindow,
      maxOutputTokens: dto.maxOutputTokens,
      templateModelId: dto.templateModelId,
      catalogVersion: dto.catalogVersion,
      configVersion: dto.configVersion,
    );
  }

  AssistantModelSelection _mapSelection(lucent.ModelSelectionResponse dto) {
    final effort = dto.reasoningEffort?.value;
    return AssistantModelSelection(
      modelId: dto.modelId,
      reasoningEffort: effort != null && modelReasoningEfforts.contains(effort)
          ? effort
          : null,
      configVersion: dto.configVersion,
      updatedAt: dto.updatedAt,
    );
  }

  ModelCapabilities _mapCapabilityFields(
    List<String> input,
    bool toolUse,
    String structuredOutput,
  ) {
    return ModelCapabilities(
      input: input.where(modelInputModalities.contains).toList(growable: false),
      toolUse: toolUse,
      structuredOutput: structuredOutput,
    );
  }

  ModelThinking _mapThinkingFields(
    bool supported,
    String? defaultEffort,
    List<ModelThinkingLevel> levels,
  ) {
    return ModelThinking(
      supported: supported,
      defaultEffort:
          defaultEffort != null && modelReasoningEfforts.contains(defaultEffort)
          ? defaultEffort
          : null,
      levels: levels
          .where((level) => modelReasoningEfforts.contains(level.effort))
          .toList(growable: false),
    );
  }

  List<String> _enumValues(Iterable<Object> values) {
    return values
        .map(
          (value) => switch (value) {
            final EnumValueLike like => like.value,
            _ => value.toString(),
          },
        )
        .where((value) => value != 'unknown_default_open_api')
        .toList(growable: false);
  }
}

/// Generated enums all expose a `value` string; this interface avoids dynamic
/// casts while reading it generically.
typedef EnumValueLike = ({String value});
