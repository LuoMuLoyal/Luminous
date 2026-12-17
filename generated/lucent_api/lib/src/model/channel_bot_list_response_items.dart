//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_bot_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelBotListResponseItems {
  /// Returns a new [ChannelBotListResponseItems] instance.
  ChannelBotListResponseItems({
    required this.id,

    required this.channel,

    required this.enabled,

    required this.hasSecrets,

    required this.config,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'hasSecrets', required: true, includeIfNull: false)
  final bool hasSecrets;

  @JsonKey(name: r'config', required: true, includeIfNull: true)
  final Map<String, Object>? config;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelBotListResponseItems &&
          other.id == id &&
          other.channel == channel &&
          other.enabled == enabled &&
          other.hasSecrets == hasSecrets &&
          other.config == config &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      channel.hashCode +
      enabled.hashCode +
      hasSecrets.hashCode +
      (config == null ? 0 : config.hashCode) +
      updatedAt.hashCode;

  factory ChannelBotListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ChannelBotListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelBotListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
