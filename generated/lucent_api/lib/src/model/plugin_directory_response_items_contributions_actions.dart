//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_actions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsActions {
  /// Returns a new [PluginDirectoryResponseItemsContributionsActions] instance.
  PluginDirectoryResponseItemsContributionsActions({
    required this.id,

    required this.title,

    this.description,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Locale → display string map.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Map<String, String> title;

  /// Locale → display string map.
  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final Map<String, String>? description;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsActions &&
          other.id == id &&
          other.title == title &&
          other.description == description;

  @override
  int get hashCode => id.hashCode + title.hashCode + description.hashCode;

  factory PluginDirectoryResponseItemsContributionsActions.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsActionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsActionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
