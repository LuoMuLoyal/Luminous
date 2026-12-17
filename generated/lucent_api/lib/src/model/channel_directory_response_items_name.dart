//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_directory_response_items_name.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelDirectoryResponseItemsName {
  /// Returns a new [ChannelDirectoryResponseItemsName] instance.
  ChannelDirectoryResponseItemsName({required this.en, required this.zh});

  @JsonKey(name: r'en', required: true, includeIfNull: false)
  final String en;

  @JsonKey(name: r'zh', required: true, includeIfNull: false)
  final String zh;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelDirectoryResponseItemsName &&
          other.en == en &&
          other.zh == zh;

  @override
  int get hashCode => en.hashCode + zh.hashCode;

  factory ChannelDirectoryResponseItemsName.fromJson(
    Map<String, dynamic> json,
  ) => _$ChannelDirectoryResponseItemsNameFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ChannelDirectoryResponseItemsNameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
