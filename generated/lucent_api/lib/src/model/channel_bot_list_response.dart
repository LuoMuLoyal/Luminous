//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/channel_bot_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_bot_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelBotListResponse {
  /// Returns a new [ChannelBotListResponse] instance.
  ChannelBotListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ChannelBotListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelBotListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory ChannelBotListResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelBotListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelBotListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
