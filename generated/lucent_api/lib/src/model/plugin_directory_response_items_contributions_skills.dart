//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_skills.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsSkills {
  /// Returns a new [PluginDirectoryResponseItemsContributionsSkills] instance.
  PluginDirectoryResponseItemsContributionsSkills({required this.path});

  @JsonKey(name: r'path', required: true, includeIfNull: false)
  final String path;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsSkills &&
          other.path == path;

  @override
  int get hashCode => path.hashCode;

  factory PluginDirectoryResponseItemsContributionsSkills.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsSkillsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsSkillsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
