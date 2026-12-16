//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/create_configured_model_request_capabilities.dart';
import 'package:lucent_api/src/model/create_configured_model_request_thinking.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_configured_model_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateConfiguredModelRequest {
  /// Returns a new [CreateConfiguredModelRequest] instance.
  CreateConfiguredModelRequest({
    required this.wireModelId,

    this.displayName,

    this.protocol,

    this.capabilities,

    this.thinking,

    this.contextWindow,

    this.maxOutputTokens,

    this.templateModelId,

    required this.providerId,
  });

  @JsonKey(name: r'wireModelId', required: true, includeIfNull: false)
  final String wireModelId;

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(
    name: r'protocol',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        CreateConfiguredModelRequestProtocolEnum.unknownDefaultOpenApi,
  )
  final CreateConfiguredModelRequestProtocolEnum? protocol;

  @JsonKey(name: r'capabilities', required: false, includeIfNull: false)
  final CreateConfiguredModelRequestCapabilities? capabilities;

  @JsonKey(name: r'thinking', required: false, includeIfNull: false)
  final CreateConfiguredModelRequestThinking? thinking;

  // minimum: 1
  // maximum: 100000000
  @JsonKey(name: r'contextWindow', required: false, includeIfNull: false)
  final int? contextWindow;

  // minimum: 1
  // maximum: 100000000
  @JsonKey(name: r'maxOutputTokens', required: false, includeIfNull: false)
  final int? maxOutputTokens;

  @JsonKey(name: r'templateModelId', required: false, includeIfNull: false)
  final String? templateModelId;

  @JsonKey(name: r'providerId', required: true, includeIfNull: false)
  final String providerId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateConfiguredModelRequest &&
          other.wireModelId == wireModelId &&
          other.displayName == displayName &&
          other.protocol == protocol &&
          other.capabilities == capabilities &&
          other.thinking == thinking &&
          other.contextWindow == contextWindow &&
          other.maxOutputTokens == maxOutputTokens &&
          other.templateModelId == templateModelId &&
          other.providerId == providerId;

  @override
  int get hashCode =>
      wireModelId.hashCode +
      displayName.hashCode +
      protocol.hashCode +
      capabilities.hashCode +
      thinking.hashCode +
      (contextWindow == null ? 0 : contextWindow.hashCode) +
      (maxOutputTokens == null ? 0 : maxOutputTokens.hashCode) +
      (templateModelId == null ? 0 : templateModelId.hashCode) +
      providerId.hashCode;

  factory CreateConfiguredModelRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateConfiguredModelRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateConfiguredModelRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateConfiguredModelRequestProtocolEnum {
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

  const CreateConfiguredModelRequestProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
