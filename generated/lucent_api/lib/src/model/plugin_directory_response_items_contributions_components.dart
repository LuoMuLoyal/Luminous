//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_components.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsComponents {
  /// Returns a new [PluginDirectoryResponseItemsContributionsComponents] instance.
  PluginDirectoryResponseItemsContributionsComponents({
    required this.id,

    this.surfaces,

    this.sizes,

    this.render,

    this.configSchema,

    this.data,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'surfaces', required: false, includeIfNull: false)
  final List<String>? surfaces;

  @JsonKey(name: r'sizes', required: false, includeIfNull: false)
  final List<PluginDirectoryResponseItemsContributionsComponentsSizesEnum>?
  sizes;

  @JsonKey(name: r'render', required: false, includeIfNull: false)
  final Map<String, Object>? render;

  @JsonKey(name: r'configSchema', required: false, includeIfNull: false)
  final String? configSchema;

  @JsonKey(name: r'data', required: false, includeIfNull: false)
  final List<Map<String, Object>>? data;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsComponents &&
          other.id == id &&
          other.surfaces == surfaces &&
          other.sizes == sizes &&
          other.render == render &&
          other.configSchema == configSchema &&
          other.data == data;

  @override
  int get hashCode =>
      id.hashCode +
      surfaces.hashCode +
      sizes.hashCode +
      render.hashCode +
      configSchema.hashCode +
      data.hashCode;

  factory PluginDirectoryResponseItemsContributionsComponents.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsComponentsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsComponentsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PluginDirectoryResponseItemsContributionsComponentsSizesEnum {
  @JsonValue(r'compact')
  compact(r'compact'),
  @JsonValue(r'regular')
  regular(r'regular'),
  @JsonValue(r'wide')
  wide(r'wide'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsContributionsComponentsSizesEnum(
    this.value,
  );

  final String value;

  @override
  String toString() => value;
}
