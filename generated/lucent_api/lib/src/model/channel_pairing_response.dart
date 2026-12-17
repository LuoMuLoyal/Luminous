//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_pairing_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelPairingResponse {
  /// Returns a new [ChannelPairingResponse] instance.
  ChannelPairingResponse({
    required this.code,

    required this.expiresAt,

    required this.channel,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelPairingResponse &&
          other.code == code &&
          other.expiresAt == expiresAt &&
          other.channel == channel;

  @override
  int get hashCode => code.hashCode + expiresAt.hashCode + channel.hashCode;

  factory ChannelPairingResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelPairingResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelPairingResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
