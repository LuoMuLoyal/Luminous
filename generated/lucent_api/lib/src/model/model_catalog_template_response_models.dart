//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_catalog_template_response_models_thinking.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models_capabilities.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_template_response_models.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogTemplateResponseModels {
  /// Returns a new [ModelCatalogTemplateResponseModels] instance.
  ModelCatalogTemplateResponseModels({
    required this.id,

    required this.name,

    required this.protocol,

    required this.capabilities,

    required this.thinking,

    required this.contextWindow,

    required this.maxOutputTokens,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(
    name: r'protocol',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ModelCatalogTemplateResponseModelsProtocolEnum.unknownDefaultOpenApi,
  )
  final ModelCatalogTemplateResponseModelsProtocolEnum protocol;

  @JsonKey(name: r'capabilities', required: true, includeIfNull: false)
  final ModelCatalogTemplateResponseModelsCapabilities capabilities;

  @JsonKey(name: r'thinking', required: true, includeIfNull: false)
  final ModelCatalogTemplateResponseModelsThinking thinking;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'contextWindow', required: true, includeIfNull: true)
  final int? contextWindow;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'maxOutputTokens', required: true, includeIfNull: true)
  final int? maxOutputTokens;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogTemplateResponseModels &&
          other.id == id &&
          other.name == name &&
          other.protocol == protocol &&
          other.capabilities == capabilities &&
          other.thinking == thinking &&
          other.contextWindow == contextWindow &&
          other.maxOutputTokens == maxOutputTokens;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      protocol.hashCode +
      capabilities.hashCode +
      thinking.hashCode +
      (contextWindow == null ? 0 : contextWindow.hashCode) +
      (maxOutputTokens == null ? 0 : maxOutputTokens.hashCode);

  factory ModelCatalogTemplateResponseModels.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelCatalogTemplateResponseModelsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelCatalogTemplateResponseModelsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelCatalogTemplateResponseModelsProtocolEnum {
  @JsonValue(r'openai-completions')
  openaiCompletions(r'openai-completions'),
  @JsonValue(r'openai-responses')
  openaiResponses(r'openai-responses'),
  @JsonValue(r'openai-codex-responses')
  openaiCodexResponses(r'openai-codex-responses'),
  @JsonValue(r'azure-openai-responses')
  azureOpenaiResponses(r'azure-openai-responses'),
  @JsonValue(r'anthropic-messages')
  anthropicMessages(r'anthropic-messages'),
  @JsonValue(r'google-generative-ai')
  googleGenerativeAi(r'google-generative-ai'),
  @JsonValue(r'google-interactions')
  googleInteractions(r'google-interactions'),
  @JsonValue(r'google-vertex')
  googleVertex(r'google-vertex'),
  @JsonValue(r'bedrock-converse-stream')
  bedrockConverseStream(r'bedrock-converse-stream'),
  @JsonValue(r'mistral-conversations')
  mistralConversations(r'mistral-conversations'),
  @JsonValue(r'pi-messages')
  piMessages(r'pi-messages'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelCatalogTemplateResponseModelsProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
