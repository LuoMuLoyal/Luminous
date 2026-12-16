import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/models/application/use_cases/model_selection.dart';
import 'package:luminous/features/models/domain/entities/models.dart';

const _capabilities = ModelCapabilities(
  input: <String>['text'],
  toolUse: true,
  structuredOutput: 'tools',
);

const _highAndLow = ModelThinking(
  supported: true,
  defaultEffort: null,
  levels: <ModelThinkingLevel>[
    ModelThinkingLevel(effort: 'low', wire: 'low'),
    ModelThinkingLevel(effort: 'high', wire: 'high'),
  ],
);

AssistantModel _model(String id, {ModelThinking thinking = _highAndLow}) {
  return AssistantModel(
    id: id,
    providerId: 'p1',
    wireModelId: 'wire-$id',
    displayName: 'Model $id',
    protocol: 'openai-completions',
    capabilities: _capabilities,
    thinking: thinking,
    contextWindow: null,
    maxOutputTokens: null,
    templateModelId: null,
    catalogVersion: null,
    configVersion: 1,
  );
}

void main() {
  group('resolveEffortAfterModelChange', () {
    test('keeps effort declared by the new model and resets otherwise', () {
      expect(
        resolveEffortAfterModelChange(
          model: _model('a'),
          previousEffort: 'high',
        ),
        'high',
      );
      expect(
        resolveEffortAfterModelChange(
          model: _model('a'),
          previousEffort: 'max',
        ),
        isNull,
      );
      expect(
        resolveEffortAfterModelChange(
          model: _model('a', thinking: ModelThinking.unsupported),
          previousEffort: 'high',
        ),
        isNull,
      );
      expect(
        resolveEffortAfterModelChange(model: null, previousEffort: 'high'),
        isNull,
      );
    });
  });

  group('validateProviderDraft', () {
    test('requires display name and valid custom http(s) base URL', () {
      expect(
        validateProviderDraft(
          const ModelProviderDraft(displayName: ' ', templateKey: 'openai'),
        ),
        'nameRequired',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            protocol: 'openai-completions',
          ),
        ),
        'baseUrlRequired',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            protocol: 'openai-completions',
            baseUrl: 'ftp://gateway.example/v1',
          ),
        ),
        'baseUrlInvalid',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            baseUrl: 'https://user:pass@gateway.example/v1',
            protocol: 'openai-completions',
          ),
        ),
        'baseUrlInvalid',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            protocol: 'openai-completions',
            baseUrl: 'https://gateway.example/v1',
            connection: ModelConnectionDraft(authMethod: 'oauth'),
          ),
        ),
        'authUnavailable',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            protocol: 'openai-completions',
            baseUrl: 'https://gateway.example/v1',
            connection: ModelConnectionDraft(authMethod: 'api_key'),
          ),
        ),
        'apiKeyRequired',
      );
      expect(
        validateProviderDraft(
          const ModelProviderDraft(
            displayName: 'Custom',
            protocol: 'openai-completions',
            baseUrl: 'https://gateway.example/v1',
            connection: ModelConnectionDraft(
              authMethod: 'api_key',
              apiKey: 'sk-test',
            ),
          ),
        ),
        isNull,
      );
    });

    test('validates model drafts', () {
      expect(
        validateModelDraft(
          const ModelDraft(
            providerId: 'p1',
            wireModelId: '',
            displayName: 'x',
            protocol: 'openai-completions',
          ),
        ),
        'wireModelIdRequired',
      );
      expect(
        validateModelDraft(
          const ModelDraft(
            providerId: 'p1',
            wireModelId: 'm',
            displayName: 'x',
            protocol: 'openai-completions',
          ),
        ),
        isNull,
      );
    });
  });
}
