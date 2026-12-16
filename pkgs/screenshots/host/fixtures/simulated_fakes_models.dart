// Simulated model-configuration dataset for `/settings/ai/models` and the
// assistant model selector.
import 'dart:convert';
import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart'
    show AssistantAttachmentView;
import 'package:luminous/features/assistant/domain/repositories/assistant.dart'
    show AssistantAttachmentsRepository;
import 'package:luminous/features/models/domain/entities/models.dart';
import 'package:luminous/features/models/domain/repositories/models.dart';
import 'package:luminous/shared/domain/failure.dart';

const _imageCapabilities = ModelCapabilities(
  input: <String>['text', 'image'],
  toolUse: true,
  structuredOutput: 'tools',
);

const _textCapabilities = ModelCapabilities(
  input: <String>['text'],
  toolUse: true,
  structuredOutput: 'tools',
);

const _thinking = ModelThinking(
  supported: true,
  defaultEffort: 'medium',
  levels: <ModelThinkingLevel>[
    ModelThinkingLevel(effort: 'low', wire: 'low'),
    ModelThinkingLevel(effort: 'medium', wire: 'medium'),
    ModelThinkingLevel(effort: 'high', wire: 'high'),
  ],
);

const _catalogVersion = '1.9.0';

AssistantModelConnection _activeConnection(String id) {
  return AssistantModelConnection(
    id: id,
    displayName: '默认连接',
    authMethod: 'api_key',
    status: 'active',
    modelAllowList: null,
    cloudConfig: const <String, String>{},
    identitySummary: null,
    credentialVersion: 1,
    hasCredential: true,
    expiresAt: null,
    lastVerifiedAt: '2026-06-18T09:00:00Z',
    disconnectedAt: null,
  );
}

class SimulatedModelsRepository implements AssistantModelsRepository {
  SimulatedModelsRepository();

  final List<AssistantModelProvider> _providers = <AssistantModelProvider>[
    AssistantModelProvider(
      id: 'prov-openai',
      templateKey: 'openai',
      templateVersion: _catalogVersion,
      displayName: 'OpenAI',
      protocol: 'openai-responses',
      baseUrl: 'https://api.openai.com/v1',
      config: const <String, Object>{},
      credentialHeaderNames: const <String>['Authorization'],
      configVersion: 2,
      connections: <AssistantModelConnection>[_activeConnection('conn-openai')],
      createdAt: '2026-06-10T08:00:00Z',
      updatedAt: '2026-06-18T09:00:00Z',
    ),
    AssistantModelProvider(
      id: 'prov-anthropic',
      templateKey: 'anthropic',
      templateVersion: _catalogVersion,
      displayName: 'Anthropic',
      protocol: 'anthropic-messages',
      baseUrl: 'https://api.anthropic.com/v1',
      config: const <String, Object>{},
      credentialHeaderNames: const <String>['x-api-key'],
      configVersion: 1,
      connections: <AssistantModelConnection>[
        _activeConnection('conn-anthropic'),
      ],
      createdAt: '2026-06-12T08:00:00Z',
      updatedAt: '2026-06-18T09:00:00Z',
    ),
    AssistantModelProvider(
      id: 'prov-gateway',
      templateKey: null,
      templateVersion: null,
      displayName: '院内模型网关',
      protocol: 'openai-completions',
      baseUrl: 'https://llm.example.org/v1',
      config: const <String, Object>{},
      credentialHeaderNames: const <String>['Authorization'],
      configVersion: 1,
      connections: <AssistantModelConnection>[
        _activeConnection('conn-gateway'),
      ],
      createdAt: '2026-06-15T08:00:00Z',
      updatedAt: '2026-06-18T09:00:00Z',
    ),
  ];

  final List<AssistantModel> _models = <AssistantModel>[
    const AssistantModel(
      id: 'model-gpt41',
      providerId: 'prov-openai',
      wireModelId: 'gpt-4.1',
      displayName: 'GPT-4.1',
      protocol: 'openai-responses',
      capabilities: _imageCapabilities,
      thinking: _thinking,
      contextWindow: 1000000,
      maxOutputTokens: 32768,
      templateModelId: 'gpt-4.1',
      catalogVersion: _catalogVersion,
      configVersion: 1,
    ),
    const AssistantModel(
      id: 'model-o3',
      providerId: 'prov-openai',
      wireModelId: 'o3',
      displayName: 'o3',
      protocol: 'openai-responses',
      capabilities: _imageCapabilities,
      thinking: _thinking,
      contextWindow: 200000,
      maxOutputTokens: 100000,
      templateModelId: 'o3',
      catalogVersion: _catalogVersion,
      configVersion: 1,
    ),
    const AssistantModel(
      id: 'model-claude',
      providerId: 'prov-anthropic',
      wireModelId: 'claude-sonnet-4-5',
      displayName: 'Claude Sonnet 4.5',
      protocol: 'anthropic-messages',
      capabilities: _imageCapabilities,
      thinking: _thinking,
      contextWindow: 200000,
      maxOutputTokens: 64000,
      templateModelId: 'claude-sonnet-4-5',
      catalogVersion: _catalogVersion,
      configVersion: 1,
    ),
    const AssistantModel(
      id: 'model-qwen',
      providerId: 'prov-gateway',
      wireModelId: 'qwen-max',
      displayName: 'Qwen Max（内网）',
      protocol: 'openai-completions',
      capabilities: _textCapabilities,
      thinking: _thinking,
      contextWindow: 32768,
      maxOutputTokens: 8192,
      templateModelId: null,
      catalogVersion: null,
      configVersion: 1,
    ),
  ];

  final Map<String, ModelCatalogTemplate> _templates =
      <String, ModelCatalogTemplate>{
        for (final template in <ModelCatalogTemplate>[
          _openAiTemplate,
          _chatGptSubscriptionTemplate,
          _anthropicTemplate,
          _geminiTemplate,
          _bedrockTemplate,
        ])
          template.summary.key: template,
      };

  AssistantModelSelection _selection = const AssistantModelSelection(
    modelId: 'model-gpt41',
    reasoningEffort: 'high',
    configVersion: 2,
    updatedAt: '2026-06-18T09:00:00Z',
  );

  LucentFailure _unsupported() => LucentFailure.business(message: 'simulated');

  @override
  TaskEither<LucentFailure, ModelCatalogPage> listCatalog({
    String? query,
    String? cursor,
    int? limit,
  }) {
    final q = query?.trim().toLowerCase() ?? '';
    final items = _templates.values
        .map((template) => template.summary)
        .where(
          (item) =>
              q.isEmpty ||
              item.name.toLowerCase().contains(q) ||
              item.key.toLowerCase().contains(q),
        )
        .toList(growable: false);
    return TaskEither.right(ModelCatalogPage(items: items, nextCursor: null));
  }

  @override
  TaskEither<LucentFailure, ModelCatalogTemplate> getCatalogTemplate(
    String key,
  ) {
    final template = _templates[key];
    if (template == null) return TaskEither.left(_unsupported());
    return TaskEither.right(template);
  }

  @override
  TaskEither<LucentFailure, AssistantModelProviderPage> listProviders({
    String? cursor,
    int? limit,
  }) {
    return TaskEither.right(
      AssistantModelProviderPage(
        items: List<AssistantModelProvider>.unmodifiable(_providers),
        nextCursor: null,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> createProvider(
    ModelProviderDraft draft,
  ) {
    final provider = AssistantModelProvider(
      id: 'prov-${_providers.length + 1}',
      templateKey: draft.templateKey,
      templateVersion: draft.templateKey == null ? null : _catalogVersion,
      displayName: draft.displayName,
      protocol: draft.protocol ?? 'openai-completions',
      baseUrl: draft.baseUrl,
      config: Map<String, Object>.from(draft.config),
      credentialHeaderNames: const <String>['Authorization'],
      configVersion: 1,
      connections: <AssistantModelConnection>[
        _activeConnection('conn-new-${_providers.length + 1}'),
      ],
      createdAt: '2026-06-18T09:00:00Z',
      updatedAt: '2026-06-18T09:00:00Z',
    );
    _providers.add(provider);
    return TaskEither.right(provider);
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> updateProvider(
    String id, {
    String? displayName,
    String? protocol,
    String? baseUrl,
    Map<String, String>? config,
  }) {
    final index = _providers.indexWhere((provider) => provider.id == id);
    if (index < 0) return TaskEither.left(_unsupported());
    final current = _providers[index];
    final updated = AssistantModelProvider(
      id: current.id,
      templateKey: current.templateKey,
      templateVersion: current.templateVersion,
      displayName: displayName ?? current.displayName,
      protocol: protocol ?? current.protocol,
      baseUrl: baseUrl ?? current.baseUrl,
      config: config == null
          ? current.config
          : Map<String, Object>.from(config),
      credentialHeaderNames: current.credentialHeaderNames,
      configVersion: current.configVersion + 1,
      connections: current.connections,
      createdAt: current.createdAt,
      updatedAt: '2026-06-18T09:00:00Z',
    );
    _providers[index] = updated;
    return TaskEither.right(updated);
  }

  @override
  TaskEither<LucentFailure, void> deleteProvider(String id) {
    _providers.removeWhere((provider) => provider.id == id);
    _models.removeWhere((model) => model.providerId == id);
    if (_selection.modelId != null &&
        _models.every((model) => model.id != _selection.modelId)) {
      _selection = AssistantModelSelection.deploymentDefault;
    }
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, AssistantModelProvider> createConnection(
    String providerId,
    ModelConnectionDraft draft,
  ) {
    final index = _providers.indexWhere(
      (provider) => provider.id == providerId,
    );
    if (index < 0) return TaskEither.left(_unsupported());
    final current = _providers[index];
    final connection = _activeConnection(
      'conn-${current.connections.length + 1}',
    );
    final updated = AssistantModelProvider(
      id: current.id,
      templateKey: current.templateKey,
      templateVersion: current.templateVersion,
      displayName: current.displayName,
      protocol: current.protocol,
      baseUrl: current.baseUrl,
      config: current.config,
      credentialHeaderNames: current.credentialHeaderNames,
      configVersion: current.configVersion + 1,
      connections: <AssistantModelConnection>[
        ...current.connections,
        connection,
      ],
      createdAt: current.createdAt,
      updatedAt: '2026-06-18T09:00:00Z',
    );
    _providers[index] = updated;
    return TaskEither.right(updated);
  }

  @override
  TaskEither<LucentFailure, void> deleteConnection(String connectionId) {
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, AssistantModelPage> listConfiguredModels({
    String? cursor,
    int? limit,
  }) {
    return TaskEither.right(
      AssistantModelPage(
        items: List<AssistantModel>.unmodifiable(_models),
        nextCursor: null,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AssistantModel> createConfiguredModel(
    ModelDraft draft,
  ) {
    final model = AssistantModel(
      id: 'model-${_models.length + 1}',
      providerId: draft.providerId,
      wireModelId: draft.wireModelId,
      displayName: draft.displayName,
      protocol: draft.protocol,
      capabilities: draft.capabilities ?? _imageCapabilities,
      thinking: draft.thinking ?? _thinking,
      contextWindow: draft.contextWindow,
      maxOutputTokens: draft.maxOutputTokens,
      templateModelId: draft.templateModelId,
      catalogVersion: _catalogVersion,
      configVersion: 1,
    );
    _models.add(model);
    return TaskEither.right(model);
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
    final index = _models.indexWhere((model) => model.id == id);
    if (index < 0) return TaskEither.left(_unsupported());
    final current = _models[index];
    final updated = AssistantModel(
      id: current.id,
      providerId: current.providerId,
      wireModelId: wireModelId ?? current.wireModelId,
      displayName: displayName ?? current.displayName,
      protocol: protocol ?? current.protocol,
      capabilities: capabilities ?? current.capabilities,
      thinking: thinking ?? current.thinking,
      contextWindow: contextWindow ?? current.contextWindow,
      maxOutputTokens: maxOutputTokens ?? current.maxOutputTokens,
      templateModelId: current.templateModelId,
      catalogVersion: current.catalogVersion,
      configVersion: current.configVersion + 1,
    );
    _models[index] = updated;
    return TaskEither.right(updated);
  }

  @override
  TaskEither<LucentFailure, void> deleteConfiguredModel(String id) {
    _models.removeWhere((model) => model.id == id);
    if (_selection.modelId == id) {
      _selection = AssistantModelSelection.deploymentDefault;
    }
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, ModelProviderTestResult> testProvider(String id) {
    return TaskEither.right(
      const ModelProviderTestResult(
        ok: true,
        classification: 'ok',
        checked: 'chat',
        modelCount: 2,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AssistantModelTestResult> testConfiguredModel(
    String id,
  ) {
    return TaskEither.right(
      const AssistantModelTestResult(
        ok: true,
        classification: 'ok',
        latencyMs: 420,
        providerName: 'OpenAI',
        modelId: 'gpt-4.1',
        modelName: 'GPT-4.1',
      ),
    );
  }

  @override
  TaskEither<LucentFailure, ModelDiscoveryResult> discoverModels(
    ModelDiscoveryDraft draft,
  ) {
    return TaskEither.right(
      const ModelDiscoveryResult(
        supported: true,
        ok: true,
        classification: 'ok',
        items: <DiscoveredModel>[
          DiscoveredModel(id: 'gpt-4.1', displayName: 'GPT-4.1'),
        ],
        nextCursor: null,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AssistantModelSelection> getSelection() {
    return TaskEither.right(_selection);
  }

  @override
  TaskEither<LucentFailure, AssistantModelSelection> putSelection({
    required String? modelId,
    required String? reasoningEffort,
  }) {
    _selection = AssistantModelSelection(
      modelId: modelId,
      reasoningEffort: reasoningEffort,
      configVersion: (_selection.configVersion ?? 1) + 1,
      updatedAt: '2026-06-18T09:00:00Z',
    );
    return TaskEither.right(_selection);
  }
}

/// Simulated private-attachment uploader: returns an immediately ready view.
class SimulatedAssistantAttachmentsRepository
    implements AssistantAttachmentsRepository {
  int _count = 0;

  @override
  TaskEither<LucentFailure, AssistantAttachmentView> uploadImageAttachment({
    required Uint8List bytes,
    required String contentType,
  }) {
    _count += 1;
    return TaskEither.right(
      AssistantAttachmentView(
        id: 'att-sim-$_count',
        status: 'ready',
        contentType: contentType,
        sizeBytes: bytes.length,
        url: 'https://cdn.example.invalid/assistant/photo-$_count.png',
      ),
    );
  }
}

const ModelCatalogTemplateSummary _openAiSummary = ModelCatalogTemplateSummary(
  key: 'openai',
  name: 'OpenAI',
  defaultBaseUrl: 'https://api.openai.com/v1',
  apiKey: true,
  oauthName: null,
  authMethods: <String>['api_key'],
  modelCount: 4,
  catalogVersion: _catalogVersion,
);

const ModelCatalogTemplateSummary _chatGptSummary = ModelCatalogTemplateSummary(
  key: 'openai-codex',
  name: 'ChatGPT 订阅',
  defaultBaseUrl: 'https://chatgpt.com/backend-api/codex',
  apiKey: false,
  oauthName: 'ChatGPT 订阅登录',
  authMethods: <String>['oauth'],
  modelCount: 2,
  catalogVersion: _catalogVersion,
);

const ModelCatalogTemplateSummary _anthropicSummary =
    ModelCatalogTemplateSummary(
      key: 'anthropic',
      name: 'Anthropic',
      defaultBaseUrl: 'https://api.anthropic.com/v1',
      apiKey: true,
      oauthName: null,
      authMethods: <String>['api_key'],
      modelCount: 3,
      catalogVersion: _catalogVersion,
    );

const ModelCatalogTemplateSummary _geminiSummary = ModelCatalogTemplateSummary(
  key: 'google',
  name: 'Google Gemini',
  defaultBaseUrl: 'https://generativelanguage.googleapis.com',
  apiKey: true,
  oauthName: null,
  authMethods: <String>['api_key'],
  modelCount: 3,
  catalogVersion: _catalogVersion,
);

const ModelCatalogTemplateSummary _bedrockSummary = ModelCatalogTemplateSummary(
  key: 'amazon-bedrock',
  name: 'Amazon Bedrock',
  defaultBaseUrl: null,
  apiKey: false,
  oauthName: null,
  authMethods: <String>['cloud'],
  modelCount: 5,
  catalogVersion: _catalogVersion,
);

const List<ModelCatalogEntry> _defaultEntries = <ModelCatalogEntry>[
  ModelCatalogEntry(
    id: 'gpt-4.1',
    name: 'GPT-4.1',
    protocol: 'openai-responses',
    capabilities: _imageCapabilities,
    thinking: _thinking,
    contextWindow: 1000000,
    maxOutputTokens: 32768,
  ),
  ModelCatalogEntry(
    id: 'o3',
    name: 'o3',
    protocol: 'openai-responses',
    capabilities: _imageCapabilities,
    thinking: _thinking,
    contextWindow: 200000,
    maxOutputTokens: 100000,
  ),
  ModelCatalogEntry(
    id: 'gpt-4.1-mini',
    name: 'GPT-4.1 mini',
    protocol: 'openai-responses',
    capabilities: _imageCapabilities,
    thinking: _thinking,
    contextWindow: 1000000,
    maxOutputTokens: 32768,
  ),
  ModelCatalogEntry(
    id: 'gpt-4o',
    name: 'GPT-4o',
    protocol: 'openai-responses',
    capabilities: _imageCapabilities,
    thinking: _thinking,
    contextWindow: 128000,
    maxOutputTokens: 16384,
  ),
];

ModelCatalogTemplate _template(
  ModelCatalogTemplateSummary summary,
  List<ModelCatalogEntry> models,
) {
  return ModelCatalogTemplate(
    summary: summary,
    authOptions: <ModelCatalogAuthOption>[
      ModelCatalogAuthOption(
        method: summary.authMethods.first,
        label: summary.authMethods.first == 'api_key'
            ? 'API Key'
            : summary.authMethods.first == 'oauth'
            ? '账号授权'
            : '云账号',
        secretFields: summary.authMethods.first == 'api_key'
            ? const <String>['apiKey']
            : const <String>[],
        configFields: const <String>[],
      ),
    ],
    configFields: const <String>[],
    models: models,
  );
}

final ModelCatalogTemplate _openAiTemplate = _template(
  _openAiSummary,
  _defaultEntries,
);
final ModelCatalogTemplate _chatGptSubscriptionTemplate = _template(
  _chatGptSummary,
  _defaultEntries.take(2).toList(growable: false),
);
final ModelCatalogTemplate _anthropicTemplate =
    _template(_anthropicSummary, const <ModelCatalogEntry>[
      ModelCatalogEntry(
        id: 'claude-sonnet-4-5',
        name: 'Claude Sonnet 4.5',
        protocol: 'anthropic-messages',
        capabilities: _imageCapabilities,
        thinking: _thinking,
        contextWindow: 200000,
        maxOutputTokens: 64000,
      ),
      ModelCatalogEntry(
        id: 'claude-opus-4-1',
        name: 'Claude Opus 4.1',
        protocol: 'anthropic-messages',
        capabilities: _imageCapabilities,
        thinking: _thinking,
        contextWindow: 200000,
        maxOutputTokens: 32000,
      ),
      ModelCatalogEntry(
        id: 'claude-haiku-4-5',
        name: 'Claude Haiku 4.5',
        protocol: 'anthropic-messages',
        capabilities: _imageCapabilities,
        thinking: _thinking,
        contextWindow: 200000,
        maxOutputTokens: 32000,
      ),
    ]);
final ModelCatalogTemplate _geminiTemplate =
    _template(_geminiSummary, const <ModelCatalogEntry>[
      ModelCatalogEntry(
        id: 'gemini-2.5-pro',
        name: 'Gemini 2.5 Pro',
        protocol: 'google-generative-ai',
        capabilities: _imageCapabilities,
        thinking: _thinking,
        contextWindow: 1048576,
        maxOutputTokens: 65536,
      ),
    ]);
final ModelCatalogTemplate _bedrockTemplate =
    _template(_bedrockSummary, const <ModelCatalogEntry>[
      ModelCatalogEntry(
        id: 'anthropic.claude-sonnet-4-5-v1:0',
        name: 'Claude Sonnet 4.5',
        protocol: 'bedrock-converse-stream',
        capabilities: _imageCapabilities,
        thinking: _thinking,
        contextWindow: 200000,
        maxOutputTokens: 64000,
      ),
    ]);

/// 48×48 PNG placeholder used by the assistant composer draft screenshot.
Uint8List simulatedAssistantDraftImageBytes() => base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAIAAADYYG7QAAAATUlEQVR42u3WsQkAIAxFwQzqVA7oICJoKzZaBjl4fa75kCi1pSqAgICAgICAgG71MfeAgIC+Ah233wMCygoyeyAgIE8+EBAQEBBQetACTUXsXo9TxcwAAAAASUVORK5CYII=',
);
