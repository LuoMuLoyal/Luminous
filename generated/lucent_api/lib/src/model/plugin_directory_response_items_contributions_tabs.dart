//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_tabs.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsTabs {
  /// Returns a new [PluginDirectoryResponseItemsContributionsTabs] instance.
  PluginDirectoryResponseItemsContributionsTabs({
    required this.id,

    required this.path,

    required this.title,

    this.group,

    this.icon,

    this.order,

    this.defaultVisible,

    this.special,

    this.public,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'path', required: true, includeIfNull: false)
  final String path;

  /// Locale → display string map.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Map<String, String> title;

  /// Locale → display string map.
  @JsonKey(name: r'group', required: false, includeIfNull: false)
  final Map<String, String>? group;

  @JsonKey(name: r'icon', required: false, includeIfNull: false)
  final String? icon;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'order', required: false, includeIfNull: false)
  final int? order;

  @JsonKey(name: r'defaultVisible', required: false, includeIfNull: false)
  final bool? defaultVisible;

  @JsonKey(name: r'special', required: false, includeIfNull: false)
  final bool? special;

  @JsonKey(name: r'public', required: false, includeIfNull: false)
  final bool? public;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsTabs &&
          other.id == id &&
          other.path == path &&
          other.title == title &&
          other.group == group &&
          other.icon == icon &&
          other.order == order &&
          other.defaultVisible == defaultVisible &&
          other.special == special &&
          other.public == public;

  @override
  int get hashCode =>
      id.hashCode +
      path.hashCode +
      title.hashCode +
      group.hashCode +
      icon.hashCode +
      order.hashCode +
      defaultVisible.hashCode +
      special.hashCode +
      public.hashCode;

  factory PluginDirectoryResponseItemsContributionsTabs.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsTabsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsTabsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
