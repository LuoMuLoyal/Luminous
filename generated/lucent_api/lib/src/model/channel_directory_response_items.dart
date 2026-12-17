//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/channel_directory_response_items_name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_directory_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelDirectoryResponseItems {
  /// Returns a new [ChannelDirectoryResponseItems] instance.
  ChannelDirectoryResponseItems({
    required this.id,

    required this.name,

    required this.pluginId,

    required this.version,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final ChannelDirectoryResponseItemsName name;

  @JsonKey(name: r'pluginId', required: true, includeIfNull: false)
  final String pluginId;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelDirectoryResponseItems &&
          other.id == id &&
          other.name == name &&
          other.pluginId == pluginId &&
          other.version == version;

  @override
  int get hashCode =>
      id.hashCode + name.hashCode + pluginId.hashCode + version.hashCode;

  factory ChannelDirectoryResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ChannelDirectoryResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelDirectoryResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
