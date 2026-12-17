//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/channel_binding_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_binding_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelBindingListResponse {
  /// Returns a new [ChannelBindingListResponse] instance.
  ChannelBindingListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ChannelBindingListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelBindingListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory ChannelBindingListResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelBindingListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelBindingListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
