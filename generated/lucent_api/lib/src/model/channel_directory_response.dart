//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/channel_directory_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_directory_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelDirectoryResponse {
  /// Returns a new [ChannelDirectoryResponse] instance.
  ChannelDirectoryResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ChannelDirectoryResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelDirectoryResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory ChannelDirectoryResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelDirectoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelDirectoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
