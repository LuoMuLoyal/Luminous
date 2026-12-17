//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_install_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginInstallListResponseItems {
  /// Returns a new [PluginInstallListResponseItems] instance.
  PluginInstallListResponseItems({
    required this.pluginId,

    required this.version,

    required this.enabled,

    required this.revision,

    required this.updatedAt,
  });

  @JsonKey(name: r'pluginId', required: true, includeIfNull: false)
  final String pluginId;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  /// Optimistic-concurrency token; send back as ifVersion.
  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'revision', required: true, includeIfNull: false)
  final int revision;

  /// ISO-8601 timestamp of the last write.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginInstallListResponseItems &&
          other.pluginId == pluginId &&
          other.version == version &&
          other.enabled == enabled &&
          other.revision == revision &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      pluginId.hashCode +
      version.hashCode +
      enabled.hashCode +
      revision.hashCode +
      updatedAt.hashCode;

  factory PluginInstallListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$PluginInstallListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$PluginInstallListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
