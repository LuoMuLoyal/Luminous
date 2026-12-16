//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_conversation_response_messages_attachments.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantConversationResponseMessagesAttachments {
  /// Returns a new [AssistantConversationResponseMessagesAttachments] instance.
  AssistantConversationResponseMessagesAttachments({
    required this.id,

    required this.status,

    required this.contentType,

    required this.sizeBytes,

    required this.url,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AssistantConversationResponseMessagesAttachmentsStatusEnum
        .unknownDefaultOpenApi,
  )
  final AssistantConversationResponseMessagesAttachmentsStatusEnum status;

  @JsonKey(name: r'contentType', required: true, includeIfNull: true)
  final String? contentType;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: true)
  final int? sizeBytes;

  @JsonKey(name: r'url', required: true, includeIfNull: true)
  final String? url;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantConversationResponseMessagesAttachments &&
          other.id == id &&
          other.status == status &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.url == url;

  @override
  int get hashCode =>
      id.hashCode +
      status.hashCode +
      (contentType == null ? 0 : contentType.hashCode) +
      (sizeBytes == null ? 0 : sizeBytes.hashCode) +
      (url == null ? 0 : url.hashCode);

  factory AssistantConversationResponseMessagesAttachments.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantConversationResponseMessagesAttachmentsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantConversationResponseMessagesAttachmentsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AssistantConversationResponseMessagesAttachmentsStatusEnum {
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'unavailable')
  unavailable(r'unavailable'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AssistantConversationResponseMessagesAttachmentsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
