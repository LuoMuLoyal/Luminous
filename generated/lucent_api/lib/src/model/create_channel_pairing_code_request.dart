//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_channel_pairing_code_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateChannelPairingCodeRequest {
  /// Returns a new [CreateChannelPairingCodeRequest] instance.
  CreateChannelPairingCodeRequest({this.channel});

  /// Target channel key; omit or empty for any channel.
  @JsonKey(name: r'channel', required: false, includeIfNull: false)
  final String? channel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateChannelPairingCodeRequest && other.channel == channel;

  @override
  int get hashCode => channel.hashCode;

  factory CreateChannelPairingCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateChannelPairingCodeRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateChannelPairingCodeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
