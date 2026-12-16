//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/update_model_provider_request_config.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_model_provider_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateModelProviderRequest {
  /// Returns a new [UpdateModelProviderRequest] instance.
  UpdateModelProviderRequest({
    this.displayName,

    this.protocol,

    this.baseUrl,

    this.config,

    this.credentialHeaderNames,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(
    name: r'protocol',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        UpdateModelProviderRequestProtocolEnum.unknownDefaultOpenApi,
  )
  final UpdateModelProviderRequestProtocolEnum? protocol;

  @JsonKey(name: r'baseUrl', required: false, includeIfNull: false)
  final String? baseUrl;

  @JsonKey(name: r'config', required: false, includeIfNull: false)
  final UpdateModelProviderRequestConfig? config;

  @JsonKey(
    name: r'credentialHeaderNames',
    required: false,
    includeIfNull: false,
  )
  final List<String>? credentialHeaderNames;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateModelProviderRequest &&
          other.displayName == displayName &&
          other.protocol == protocol &&
          other.baseUrl == baseUrl &&
          other.config == config &&
          other.credentialHeaderNames == credentialHeaderNames;

  @override
  int get hashCode =>
      displayName.hashCode +
      (protocol == null ? 0 : protocol.hashCode) +
      (baseUrl == null ? 0 : baseUrl.hashCode) +
      config.hashCode +
      credentialHeaderNames.hashCode;

  factory UpdateModelProviderRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateModelProviderRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateModelProviderRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateModelProviderRequestProtocolEnum {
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

  const UpdateModelProviderRequestProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
