//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_permissions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsPermissions {
  /// Returns a new [PluginDirectoryResponseItemsPermissions] instance.
  PluginDirectoryResponseItemsPermissions({
    required this.scope,

    this.resources,

    required this.reason,
  });

  @JsonKey(name: r'scope', required: true, includeIfNull: false)
  final String scope;

  @JsonKey(name: r'resources', required: false, includeIfNull: false)
  final List<String>? resources;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsPermissions &&
          other.scope == scope &&
          other.resources == resources &&
          other.reason == reason;

  @override
  int get hashCode => scope.hashCode + resources.hashCode + reason.hashCode;

  factory PluginDirectoryResponseItemsPermissions.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsPermissionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsPermissionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
