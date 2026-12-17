//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resolve_channel_binding_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResolveChannelBindingRequest {
  /// Returns a new [ResolveChannelBindingRequest] instance.
  ResolveChannelBindingRequest({
    required this.channel,

    required this.platformUserId,

    this.platformConversationId,

    this.pairingCode,
  });

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'platformUserId', required: true, includeIfNull: false)
  final String platformUserId;

  @JsonKey(
    name: r'platformConversationId',
    required: false,
    includeIfNull: false,
  )
  final String? platformConversationId;

  @JsonKey(name: r'pairingCode', required: false, includeIfNull: false)
  final String? pairingCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolveChannelBindingRequest &&
          other.channel == channel &&
          other.platformUserId == platformUserId &&
          other.platformConversationId == platformConversationId &&
          other.pairingCode == pairingCode;

  @override
  int get hashCode =>
      channel.hashCode +
      platformUserId.hashCode +
      platformConversationId.hashCode +
      pairingCode.hashCode;

  factory ResolveChannelBindingRequest.fromJson(Map<String, dynamic> json) =>
      _$ResolveChannelBindingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ResolveChannelBindingRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
