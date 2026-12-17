//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'send_channel_message_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendChannelMessageRequest {
  /// Returns a new [SendChannelMessageRequest] instance.
  SendChannelMessageRequest({
    required this.channel,

    required this.bindingId,

    required this.text,
  });

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'bindingId', required: true, includeIfNull: false)
  final String bindingId;

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SendChannelMessageRequest &&
          other.channel == channel &&
          other.bindingId == bindingId &&
          other.text == text;

  @override
  int get hashCode => channel.hashCode + bindingId.hashCode + text.hashCode;

  factory SendChannelMessageRequest.fromJson(Map<String, dynamic> json) =>
      _$SendChannelMessageRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SendChannelMessageRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
