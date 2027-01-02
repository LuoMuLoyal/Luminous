//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_settings_options.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsSettingsOptions {
  /// Returns a new [PluginDirectoryResponseItemsContributionsSettingsOptions] instance.
  PluginDirectoryResponseItemsContributionsSettingsOptions({
    required this.value,

    required this.label,
  });

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final String value;

  /// Locale → display string map.
  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final Map<String, String> label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsSettingsOptions &&
          other.value == value &&
          other.label == label;

  @override
  int get hashCode => value.hashCode + label.hashCode;

  factory PluginDirectoryResponseItemsContributionsSettingsOptions.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsSettingsOptionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsSettingsOptionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
