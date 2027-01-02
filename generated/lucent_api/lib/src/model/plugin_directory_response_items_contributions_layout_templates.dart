//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_layout_templates.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsLayoutTemplates {
  /// Returns a new [PluginDirectoryResponseItemsContributionsLayoutTemplates] instance.
  PluginDirectoryResponseItemsContributionsLayoutTemplates({
    required this.id,

    required this.surface,

    required this.path,

    this.isDefault,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'surface', required: true, includeIfNull: false)
  final String surface;

  @JsonKey(name: r'path', required: true, includeIfNull: false)
  final String path;

  @JsonKey(name: r'isDefault', required: false, includeIfNull: false)
  final bool? isDefault;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsLayoutTemplates &&
          other.id == id &&
          other.surface == surface &&
          other.path == path &&
          other.isDefault == isDefault;

  @override
  int get hashCode =>
      id.hashCode + surface.hashCode + path.hashCode + isDefault.hashCode;

  factory PluginDirectoryResponseItemsContributionsLayoutTemplates.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsLayoutTemplatesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsLayoutTemplatesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
