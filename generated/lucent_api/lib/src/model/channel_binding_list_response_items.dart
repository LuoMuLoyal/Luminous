//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_binding_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelBindingListResponseItems {
  /// Returns a new [ChannelBindingListResponseItems] instance.
  ChannelBindingListResponseItems({
    required this.id,

    required this.channel,

    required this.platformUserId,

    required this.platformConversationId,

    required this.conversationId,

    required this.enabled,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'platformUserId', required: true, includeIfNull: false)
  final String platformUserId;

  @JsonKey(name: r'platformConversationId', required: true, includeIfNull: true)
  final String? platformConversationId;

  @JsonKey(name: r'conversationId', required: true, includeIfNull: true)
  final String? conversationId;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelBindingListResponseItems &&
          other.id == id &&
          other.channel == channel &&
          other.platformUserId == platformUserId &&
          other.platformConversationId == platformConversationId &&
          other.conversationId == conversationId &&
          other.enabled == enabled &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      channel.hashCode +
      platformUserId.hashCode +
      (platformConversationId == null ? 0 : platformConversationId.hashCode) +
      (conversationId == null ? 0 : conversationId.hashCode) +
      enabled.hashCode +
      updatedAt.hashCode;

  factory ChannelBindingListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ChannelBindingListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ChannelBindingListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
