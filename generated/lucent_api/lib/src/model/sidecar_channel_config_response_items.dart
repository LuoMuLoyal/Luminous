//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sidecar_channel_config_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SidecarChannelConfigResponseItems {
  /// Returns a new [SidecarChannelConfigResponseItems] instance.
  SidecarChannelConfigResponseItems({
    required this.userId,

    required this.channel,

    required this.config,

    required this.secrets,
  });

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'config', required: true, includeIfNull: true)
  final Map<String, Object>? config;

  @JsonKey(name: r'secrets', required: true, includeIfNull: false)
  final Map<String, String> secrets;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SidecarChannelConfigResponseItems &&
          other.userId == userId &&
          other.channel == channel &&
          other.config == config &&
          other.secrets == secrets;

  @override
  int get hashCode =>
      userId.hashCode +
      channel.hashCode +
      (config == null ? 0 : config.hashCode) +
      secrets.hashCode;

  factory SidecarChannelConfigResponseItems.fromJson(
    Map<String, dynamic> json,
  ) => _$SidecarChannelConfigResponseItemsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SidecarChannelConfigResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
