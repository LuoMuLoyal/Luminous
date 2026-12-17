//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resolve_channel_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResolveChannelResponse {
  /// Returns a new [ResolveChannelResponse] instance.
  ResolveChannelResponse({
    required this.bound,

    this.reason,

    this.bindingId,

    this.userId,

    this.conversationId,

    this.channel,

    this.platformUserId,
  });

  @JsonKey(name: r'bound', required: true, includeIfNull: false)
  final bool bound;

  @JsonKey(
    name: r'reason',
    required: false,
    includeIfNull: false,
    unknownEnumValue: ResolveChannelResponseReasonEnum.unknownDefaultOpenApi,
  )
  final ResolveChannelResponseReasonEnum? reason;

  @JsonKey(name: r'bindingId', required: false, includeIfNull: false)
  final String? bindingId;

  @JsonKey(name: r'userId', required: false, includeIfNull: false)
  final String? userId;

  @JsonKey(name: r'conversationId', required: false, includeIfNull: false)
  final String? conversationId;

  @JsonKey(name: r'channel', required: false, includeIfNull: false)
  final String? channel;

  @JsonKey(name: r'platformUserId', required: false, includeIfNull: false)
  final String? platformUserId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolveChannelResponse &&
          other.bound == bound &&
          other.reason == reason &&
          other.bindingId == bindingId &&
          other.userId == userId &&
          other.conversationId == conversationId &&
          other.channel == channel &&
          other.platformUserId == platformUserId;

  @override
  int get hashCode =>
      bound.hashCode +
      reason.hashCode +
      bindingId.hashCode +
      userId.hashCode +
      (conversationId == null ? 0 : conversationId.hashCode) +
      channel.hashCode +
      platformUserId.hashCode;

  factory ResolveChannelResponse.fromJson(Map<String, dynamic> json) =>
      _$ResolveChannelResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ResolveChannelResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ResolveChannelResponseReasonEnum {
  @JsonValue(r'unbound')
  unbound(r'unbound'),
  @JsonValue(r'disabled')
  disabled(r'disabled'),
  @JsonValue(r'unknown_channel')
  unknownChannel(r'unknown_channel'),
  @JsonValue(r'invalid_pairing')
  invalidPairing(r'invalid_pairing'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ResolveChannelResponseReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
