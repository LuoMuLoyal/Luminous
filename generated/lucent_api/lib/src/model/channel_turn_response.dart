//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_turn_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelTurnResponse {
  /// Returns a new [ChannelTurnResponse] instance.
  ChannelTurnResponse({required this.conversationId, required this.content});

  @JsonKey(name: r'conversationId', required: true, includeIfNull: false)
  final String conversationId;

  @JsonKey(name: r'content', required: true, includeIfNull: false)
  final String content;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelTurnResponse &&
          other.conversationId == conversationId &&
          other.content == content;

  @override
  int get hashCode => conversationId.hashCode + content.hashCode;

  factory ChannelTurnResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelTurnResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelTurnResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
