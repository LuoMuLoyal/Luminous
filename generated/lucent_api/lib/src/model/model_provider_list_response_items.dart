//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_provider_list_response_items_connections.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_provider_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelProviderListResponseItems {
  /// Returns a new [ModelProviderListResponseItems] instance.
  ModelProviderListResponseItems({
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

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'templateKey', required: true, includeIfNull: true)
  final String? templateKey;

  @JsonKey(name: r'templateVersion', required: true, includeIfNull: true)
  final String? templateVersion;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(
    name: r'protocol',
    required: true,
    includeIfNull: true,
    unknownEnumValue:
        ModelProviderListResponseItemsProtocolEnum.unknownDefaultOpenApi,
  )
  final ModelProviderListResponseItemsProtocolEnum? protocol;

  @JsonKey(name: r'baseUrl', required: true, includeIfNull: true)
  final String? baseUrl;

  @JsonKey(name: r'config', required: true, includeIfNull: false)
  final Map<String, Object> config;

  @JsonKey(name: r'credentialHeaderNames', required: true, includeIfNull: false)
  final List<String> credentialHeaderNames;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'configVersion', required: true, includeIfNull: false)
  final int configVersion;

  @JsonKey(name: r'connections', required: true, includeIfNull: false)
  final List<ModelProviderListResponseItemsConnections> connections;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelProviderListResponseItems &&
          other.id == id &&
          other.templateKey == templateKey &&
          other.templateVersion == templateVersion &&
          other.displayName == displayName &&
          other.protocol == protocol &&
          other.baseUrl == baseUrl &&
          other.config == config &&
          other.credentialHeaderNames == credentialHeaderNames &&
          other.configVersion == configVersion &&
          other.connections == connections &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      (templateKey == null ? 0 : templateKey.hashCode) +
      (templateVersion == null ? 0 : templateVersion.hashCode) +
      displayName.hashCode +
      (protocol == null ? 0 : protocol.hashCode) +
      (baseUrl == null ? 0 : baseUrl.hashCode) +
      config.hashCode +
      credentialHeaderNames.hashCode +
      configVersion.hashCode +
      connections.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory ModelProviderListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ModelProviderListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ModelProviderListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelProviderListResponseItemsProtocolEnum {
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

  const ModelProviderListResponseItemsProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
