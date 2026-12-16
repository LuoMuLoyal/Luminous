//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/configured_model_response_thinking.dart';
import 'package:lucent_api/src/model/configured_model_response_capabilities.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelResponse {
  /// Returns a new [ConfiguredModelResponse] instance.
  ConfiguredModelResponse({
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

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'providerId', required: true, includeIfNull: false)
  final String providerId;

  @JsonKey(name: r'wireModelId', required: true, includeIfNull: false)
  final String wireModelId;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(
    name: r'protocol',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ConfiguredModelResponseProtocolEnum.unknownDefaultOpenApi,
  )
  final ConfiguredModelResponseProtocolEnum protocol;

  @JsonKey(name: r'capabilities', required: true, includeIfNull: false)
  final ConfiguredModelResponseCapabilities capabilities;

  @JsonKey(name: r'thinking', required: true, includeIfNull: false)
  final ConfiguredModelResponseThinking thinking;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'contextWindow', required: true, includeIfNull: true)
  final int? contextWindow;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'maxOutputTokens', required: true, includeIfNull: true)
  final int? maxOutputTokens;

  @JsonKey(name: r'templateModelId', required: true, includeIfNull: true)
  final String? templateModelId;

  @JsonKey(name: r'catalogVersion', required: true, includeIfNull: true)
  final String? catalogVersion;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'configVersion', required: true, includeIfNull: false)
  final int configVersion;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelResponse &&
          other.id == id &&
          other.providerId == providerId &&
          other.wireModelId == wireModelId &&
          other.displayName == displayName &&
          other.protocol == protocol &&
          other.capabilities == capabilities &&
          other.thinking == thinking &&
          other.contextWindow == contextWindow &&
          other.maxOutputTokens == maxOutputTokens &&
          other.templateModelId == templateModelId &&
          other.catalogVersion == catalogVersion &&
          other.configVersion == configVersion &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      providerId.hashCode +
      wireModelId.hashCode +
      displayName.hashCode +
      protocol.hashCode +
      capabilities.hashCode +
      thinking.hashCode +
      (contextWindow == null ? 0 : contextWindow.hashCode) +
      (maxOutputTokens == null ? 0 : maxOutputTokens.hashCode) +
      (templateModelId == null ? 0 : templateModelId.hashCode) +
      (catalogVersion == null ? 0 : catalogVersion.hashCode) +
      configVersion.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory ConfiguredModelResponse.fromJson(Map<String, dynamic> json) =>
      _$ConfiguredModelResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConfiguredModelResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConfiguredModelResponseProtocolEnum {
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

  const ConfiguredModelResponseProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
