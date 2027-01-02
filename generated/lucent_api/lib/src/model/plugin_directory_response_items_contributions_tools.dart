//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_tools.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsTools {
  /// Returns a new [PluginDirectoryResponseItemsContributionsTools] instance.
  PluginDirectoryResponseItemsContributionsTools({
    required this.name,

    required this.description,

    required this.inputSchema,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'inputSchema', required: true, includeIfNull: false)
  final Map<String, Object> inputSchema;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsTools &&
          other.name == name &&
          other.description == description &&
          other.inputSchema == inputSchema;

  @override
  int get hashCode =>
      name.hashCode + description.hashCode + inputSchema.hashCode;

  factory PluginDirectoryResponseItemsContributionsTools.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsToolsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsToolsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
