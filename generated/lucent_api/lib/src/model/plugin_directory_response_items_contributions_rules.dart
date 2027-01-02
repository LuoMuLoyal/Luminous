//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_rules.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsRules {
  /// Returns a new [PluginDirectoryResponseItemsContributionsRules] instance.
  PluginDirectoryResponseItemsContributionsRules({
    this.id,

    this.path,

    this.ruleIds,
  });

  @JsonKey(name: r'id', required: false, includeIfNull: false)
  final String? id;

  @JsonKey(name: r'path', required: false, includeIfNull: false)
  final String? path;

  @JsonKey(name: r'ruleIds', required: false, includeIfNull: false)
  final List<String>? ruleIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsRules &&
          other.id == id &&
          other.path == path &&
          other.ruleIds == ruleIds;

  @override
  int get hashCode => id.hashCode + path.hashCode + ruleIds.hashCode;

  factory PluginDirectoryResponseItemsContributionsRules.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsRulesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsRulesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
