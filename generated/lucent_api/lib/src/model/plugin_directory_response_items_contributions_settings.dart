//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions_settings_options.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsSettings {
  /// Returns a new [PluginDirectoryResponseItemsContributionsSettings] instance.
  PluginDirectoryResponseItemsContributionsSettings({
    required this.key,

    required this.type,

    required this.title,

    this.description,

    this.defaultValue,

    this.options,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PluginDirectoryResponseItemsContributionsSettingsTypeEnum
        .unknownDefaultOpenApi,
  )
  final PluginDirectoryResponseItemsContributionsSettingsTypeEnum type;

  /// Locale → display string map.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final Map<String, String> title;

  /// Locale → display string map.
  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final Map<String, String>? description;

  @JsonKey(name: r'defaultValue', required: false, includeIfNull: false)
  final Object? defaultValue;

  @JsonKey(name: r'options', required: false, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsSettingsOptions>? options;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsSettings &&
          other.key == key &&
          other.type == type &&
          other.title == title &&
          other.description == description &&
          other.defaultValue == defaultValue &&
          other.options == options;

  @override
  int get hashCode =>
      key.hashCode +
      type.hashCode +
      title.hashCode +
      description.hashCode +
      (defaultValue == null ? 0 : defaultValue.hashCode) +
      options.hashCode;

  factory PluginDirectoryResponseItemsContributionsSettings.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsSettingsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PluginDirectoryResponseItemsContributionsSettingsTypeEnum {
  @JsonValue(r'boolean')
  boolean(r'boolean'),
  @JsonValue(r'string')
  string(r'string'),
  @JsonValue(r'number')
  number(r'number'),
  @JsonValue(r'select')
  select(r'select'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsContributionsSettingsTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
