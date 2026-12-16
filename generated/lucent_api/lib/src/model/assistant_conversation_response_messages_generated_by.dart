//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_conversation_response_messages_generated_by.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantConversationResponseMessagesGeneratedBy {
  /// Returns a new [AssistantConversationResponseMessagesGeneratedBy] instance.
  AssistantConversationResponseMessagesGeneratedBy({
    required this.providerName,

    required this.modelId,

    required this.modelName,

    required this.reasoningEffort,
  });

  /// Display name of the provider used for this reply.
  @JsonKey(name: r'providerName', required: true, includeIfNull: false)
  final String providerName;

  /// Upstream model identifier used for this reply.
  @JsonKey(name: r'modelId', required: true, includeIfNull: false)
  final String modelId;

  /// Display name of the model used for this reply.
  @JsonKey(name: r'modelName', required: true, includeIfNull: false)
  final String modelName;

  /// Effective reasoning effort, or null when the model default applied.
  @JsonKey(name: r'reasoningEffort', required: true, includeIfNull: true)
  final String? reasoningEffort;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantConversationResponseMessagesGeneratedBy &&
          other.providerName == providerName &&
          other.modelId == modelId &&
          other.modelName == modelName &&
          other.reasoningEffort == reasoningEffort;

  @override
  int get hashCode =>
      providerName.hashCode +
      modelId.hashCode +
      modelName.hashCode +
      (reasoningEffort == null ? 0 : reasoningEffort.hashCode);

  factory AssistantConversationResponseMessagesGeneratedBy.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantConversationResponseMessagesGeneratedByFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantConversationResponseMessagesGeneratedByToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
