//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_dependencies.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsDependencies {
  /// Returns a new [PluginDirectoryResponseItemsDependencies] instance.
  PluginDirectoryResponseItemsDependencies({required this.plugins});

  @JsonKey(name: r'plugins', required: true, includeIfNull: false)
  final List<String> plugins;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsDependencies &&
          other.plugins == plugins;

  @override
  int get hashCode => plugins.hashCode;

  factory PluginDirectoryResponseItemsDependencies.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsDependenciesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsDependenciesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
