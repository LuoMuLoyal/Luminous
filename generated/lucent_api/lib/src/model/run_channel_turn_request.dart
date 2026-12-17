//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'run_channel_turn_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RunChannelTurnRequest {
  /// Returns a new [RunChannelTurnRequest] instance.
  RunChannelTurnRequest({
    required this.userId,

    required this.text,

    this.conversationId,

    this.bindingId,

    this.platformConversationId,

    this.language,
  });

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @JsonKey(name: r'conversationId', required: false, includeIfNull: false)
  final String? conversationId;

  @JsonKey(name: r'bindingId', required: false, includeIfNull: false)
  final String? bindingId;

  @JsonKey(
    name: r'platformConversationId',
    required: false,
    includeIfNull: false,
  )
  final String? platformConversationId;

  @JsonKey(name: r'language', required: false, includeIfNull: false)
  final String? language;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunChannelTurnRequest &&
          other.userId == userId &&
          other.text == text &&
          other.conversationId == conversationId &&
          other.bindingId == bindingId &&
          other.platformConversationId == platformConversationId &&
          other.language == language;

  @override
  int get hashCode =>
      userId.hashCode +
      text.hashCode +
      conversationId.hashCode +
      bindingId.hashCode +
      platformConversationId.hashCode +
      language.hashCode;

  factory RunChannelTurnRequest.fromJson(Map<String, dynamic> json) =>
      _$RunChannelTurnRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RunChannelTurnRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
