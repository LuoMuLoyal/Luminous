//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/assistant_capabilities_response_external_servers.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_tools.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_assistant_context.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_skills.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_model.dart';
import 'package:lucent_api/src/model/assistant_capabilities_response_deployment_notices.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponse {
  /// Returns a new [AssistantCapabilitiesResponse] instance.
  AssistantCapabilitiesResponse({
    required this.phase,

    required this.assistantEnabled,

    required this.assistantMemoryEnabled,

    required this.assistantContext,

    required this.chatModelConfigured,

    required this.interactiveChatReady,

    required this.model,

    required this.inputModalities,

    required this.langGraphReady,

    required this.streamingSupported,

    required this.streamingTransport,

    required this.markdownRenderingRecommended,

    required this.ragEnabled,

    this.memoryAvailable = false,

    this.memoryUnavailableReason,

    this.deploymentNotices = const [],

    required this.tools,

    required this.externalServers,

    required this.skills,

    required this.updatedAt,
  });

  /// Current backend rollout phase for the assistant.
  @JsonKey(
    name: r'phase',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AssistantCapabilitiesResponsePhaseEnum.unknownDefaultOpenApi,
  )
  final AssistantCapabilitiesResponsePhaseEnum phase;

  /// Whether the user has left the assistant enabled in settings.
  @JsonKey(name: r'assistantEnabled', required: true, includeIfNull: false)
  final bool assistantEnabled;

  /// Whether cross-conversation assistant memory reuse is enabled for this user.
  @JsonKey(
    name: r'assistantMemoryEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool assistantMemoryEnabled;

  @JsonKey(name: r'assistantContext', required: true, includeIfNull: false)
  final AssistantCapabilitiesResponseAssistantContext assistantContext;

  /// Whether the current user has an effective constructible chat model (user-configured or deployment default).
  @JsonKey(name: r'chatModelConfigured', required: true, includeIfNull: false)
  final bool chatModelConfigured;

  /// Whether an actual end-user chat interaction route is ready to be exposed.
  @JsonKey(name: r'interactiveChatReady', required: true, includeIfNull: false)
  final bool interactiveChatReady;

  @JsonKey(name: r'model', required: true, includeIfNull: true)
  final AssistantCapabilitiesResponseModel? model;

  /// Input modalities accepted by the effective usable model.
  @JsonKey(name: r'inputModalities', required: true, includeIfNull: false)
  final List<AssistantCapabilitiesResponseInputModalitiesEnum> inputModalities;

  /// Whether the LangGraph orchestration foundation is active.
  @JsonKey(name: r'langGraphReady', required: true, includeIfNull: false)
  final bool langGraphReady;

  /// Whether the current backend intends to stream responses.
  @JsonKey(name: r'streamingSupported', required: true, includeIfNull: false)
  final bool streamingSupported;

  /// Recommended streaming transport for the current chat contract.
  @JsonKey(
    name: r'streamingTransport',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AssistantCapabilitiesResponseStreamingTransportEnum
        .unknownDefaultOpenApi,
  )
  final AssistantCapabilitiesResponseStreamingTransportEnum streamingTransport;

  /// Whether the frontend should expect Markdown output and render it faithfully.
  @JsonKey(
    name: r'markdownRenderingRecommended',
    required: true,
    includeIfNull: false,
  )
  final bool markdownRenderingRecommended;

  /// Whether medicine-leaflet retrieval augmentation is currently enabled.
  @JsonKey(name: r'ragEnabled', required: true, includeIfNull: false)
  final bool ragEnabled;

  /// Whether the Mem0 memory sidecar is enabled and credentialed.
  @JsonKey(
    name: r'memoryAvailable',
    required: false,
    includeIfNull: false,
    defaultValue: false,
  )
  final bool memoryAvailable;

  /// Stable code when user memory is on but the sidecar is off.
  @JsonKey(
    name: r'memoryUnavailableReason',
    required: false,
    includeIfNull: true,
  )
  final String? memoryUnavailableReason;

  /// Deployment-level capability notices for UI banners.
  @JsonKey(
    name: r'deploymentNotices',
    required: false,
    includeIfNull: false,
    defaultValue: <AssistantCapabilitiesResponseDeploymentNotices>[],
  )
  final List<AssistantCapabilitiesResponseDeploymentNotices> deploymentNotices;

  /// Tool-by-tool capability breakdown after combining system state and user permissions.
  @JsonKey(name: r'tools', required: true, includeIfNull: false)
  final List<AssistantCapabilitiesResponseTools> tools;

  /// Connectors attached for this user, including the builtin map server when configured.
  @JsonKey(name: r'externalServers', required: true, includeIfNull: false)
  final List<AssistantCapabilitiesResponseExternalServers> externalServers;

  /// Skills installed for this user.
  @JsonKey(name: r'skills', required: true, includeIfNull: false)
  final List<AssistantCapabilitiesResponseSkills> skills;

  /// ISO-8601 timestamp of the latest related settings update.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: true)
  final String? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponse &&
          other.phase == phase &&
          other.assistantEnabled == assistantEnabled &&
          other.assistantMemoryEnabled == assistantMemoryEnabled &&
          other.assistantContext == assistantContext &&
          other.chatModelConfigured == chatModelConfigured &&
          other.interactiveChatReady == interactiveChatReady &&
          other.model == model &&
          other.inputModalities == inputModalities &&
          other.langGraphReady == langGraphReady &&
          other.streamingSupported == streamingSupported &&
          other.streamingTransport == streamingTransport &&
          other.markdownRenderingRecommended == markdownRenderingRecommended &&
          other.ragEnabled == ragEnabled &&
          other.memoryAvailable == memoryAvailable &&
          other.memoryUnavailableReason == memoryUnavailableReason &&
          other.deploymentNotices == deploymentNotices &&
          other.tools == tools &&
          other.externalServers == externalServers &&
          other.skills == skills &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      phase.hashCode +
      assistantEnabled.hashCode +
      assistantMemoryEnabled.hashCode +
      assistantContext.hashCode +
      chatModelConfigured.hashCode +
      interactiveChatReady.hashCode +
      (model == null ? 0 : model.hashCode) +
      inputModalities.hashCode +
      langGraphReady.hashCode +
      streamingSupported.hashCode +
      streamingTransport.hashCode +
      markdownRenderingRecommended.hashCode +
      ragEnabled.hashCode +
      memoryAvailable.hashCode +
      (memoryUnavailableReason == null ? 0 : memoryUnavailableReason.hashCode) +
      deploymentNotices.hashCode +
      tools.hashCode +
      externalServers.hashCode +
      skills.hashCode +
      (updatedAt == null ? 0 : updatedAt.hashCode);

  factory AssistantCapabilitiesResponse.fromJson(Map<String, dynamic> json) =>
      _$AssistantCapabilitiesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssistantCapabilitiesResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Current backend rollout phase for the assistant.
enum AssistantCapabilitiesResponsePhaseEnum {
  @JsonValue(r'foundation')
  foundation(r'foundation'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AssistantCapabilitiesResponsePhaseEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AssistantCapabilitiesResponseInputModalitiesEnum {
  @JsonValue(r'text')
  text(r'text'),
  @JsonValue(r'image')
  image(r'image'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AssistantCapabilitiesResponseInputModalitiesEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Recommended streaming transport for the current chat contract.
enum AssistantCapabilitiesResponseStreamingTransportEnum {
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AssistantCapabilitiesResponseStreamingTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
