//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'discover_models_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DiscoverModelsRequest {
  /// Returns a new [DiscoverModelsRequest] instance.
  DiscoverModelsRequest({
    required this.baseUrl,

    required this.protocol,

    this.apiKey,

    this.headers,

    this.cursor,
  });

  @JsonKey(name: r'baseUrl', required: true, includeIfNull: false)
  final String baseUrl;

  @JsonKey(
    name: r'protocol',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DiscoverModelsRequestProtocolEnum.unknownDefaultOpenApi,
  )
  final DiscoverModelsRequestProtocolEnum protocol;

  @JsonKey(name: r'apiKey', required: false, includeIfNull: false)
  final String? apiKey;

  @JsonKey(name: r'headers', required: false, includeIfNull: false)
  final Map<String, String>? headers;

  @JsonKey(name: r'cursor', required: false, includeIfNull: false)
  final String? cursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoverModelsRequest &&
          other.baseUrl == baseUrl &&
          other.protocol == protocol &&
          other.apiKey == apiKey &&
          other.headers == headers &&
          other.cursor == cursor;

  @override
  int get hashCode =>
      baseUrl.hashCode +
      protocol.hashCode +
      apiKey.hashCode +
      headers.hashCode +
      cursor.hashCode;

  factory DiscoverModelsRequest.fromJson(Map<String, dynamic> json) =>
      _$DiscoverModelsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DiscoverModelsRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DiscoverModelsRequestProtocolEnum {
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

  const DiscoverModelsRequestProtocolEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
