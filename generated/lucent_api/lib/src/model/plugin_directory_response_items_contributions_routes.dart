//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_routes.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsRoutes {
  /// Returns a new [PluginDirectoryResponseItemsContributionsRoutes] instance.
  PluginDirectoryResponseItemsContributionsRoutes({
    required this.id,

    required this.path,

    required this.title,

    this.description,

    required this.component,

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
  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final Map<String, String>? description;

  @JsonKey(name: r'component', required: true, includeIfNull: false)
  final String component;

  @JsonKey(name: r'public', required: false, includeIfNull: false)
  final bool? public;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsRoutes &&
          other.id == id &&
          other.path == path &&
          other.title == title &&
          other.description == description &&
          other.component == component &&
          other.public == public;

  @override
  int get hashCode =>
      id.hashCode +
      path.hashCode +
      title.hashCode +
      description.hashCode +
      component.hashCode +
      public.hashCode;

  factory PluginDirectoryResponseItemsContributionsRoutes.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsRoutesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsRoutesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
