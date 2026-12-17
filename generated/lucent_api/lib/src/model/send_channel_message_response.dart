//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'send_channel_message_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendChannelMessageResponse {
  /// Returns a new [SendChannelMessageResponse] instance.
  SendChannelMessageResponse({required this.ok});

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SendChannelMessageResponse && other.ok == ok;

  @override
  int get hashCode => ok.hashCode;

  factory SendChannelMessageResponse.fromJson(Map<String, dynamic> json) =>
      _$SendChannelMessageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SendChannelMessageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
