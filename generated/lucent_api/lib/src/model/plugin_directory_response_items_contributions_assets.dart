//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_assets.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsAssets {
  /// Returns a new [PluginDirectoryResponseItemsContributionsAssets] instance.
  PluginDirectoryResponseItemsContributionsAssets({
    required this.id,

    required this.path,

    this.kind,

    this.sha256,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'path', required: true, includeIfNull: false)
  final String path;

  @JsonKey(name: r'kind', required: false, includeIfNull: false)
  final String? kind;

  @JsonKey(name: r'sha256', required: false, includeIfNull: false)
  final String? sha256;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsAssets &&
          other.id == id &&
          other.path == path &&
          other.kind == kind &&
          other.sha256 == sha256;

  @override
  int get hashCode =>
      id.hashCode + path.hashCode + kind.hashCode + sha256.hashCode;

  factory PluginDirectoryResponseItemsContributionsAssets.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsAssetsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsAssetsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
