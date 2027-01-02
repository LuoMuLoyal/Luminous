//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/plugin_directory_response_items_contributions.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_network.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_permissions.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items_dependencies.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItems {
  /// Returns a new [PluginDirectoryResponseItems] instance.
  PluginDirectoryResponseItems({
    required this.id,

    required this.name,

    this.description,

    required this.publisher,

    required this.tier,

    required this.kind,

    required this.version,

    required this.minAppVersion,

    required this.pluginApi,

    required this.path,

    this.sha256,

    this.signature,

    required this.permissions,

    required this.removable,

    required this.safetyCritical,

    required this.defaultEnabled,

    required this.network,

    required this.contributions,

    required this.dependencies,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Locale → display string map.
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Map<String, String> name;

  /// Locale → display string map.
  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final Map<String, String>? description;

  @JsonKey(name: r'publisher', required: true, includeIfNull: false)
  final String publisher;

  @JsonKey(
    name: r'tier',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        PluginDirectoryResponseItemsTierEnum.unknownDefaultOpenApi,
  )
  final PluginDirectoryResponseItemsTierEnum tier;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        PluginDirectoryResponseItemsKindEnum.unknownDefaultOpenApi,
  )
  final PluginDirectoryResponseItemsKindEnum kind;

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @JsonKey(name: r'minAppVersion', required: true, includeIfNull: false)
  final String minAppVersion;

  @JsonKey(name: r'pluginApi', required: true, includeIfNull: false)
  final String pluginApi;

  @JsonKey(name: r'path', required: true, includeIfNull: false)
  final String path;

  @JsonKey(name: r'sha256', required: false, includeIfNull: false)
  final String? sha256;

  @JsonKey(name: r'signature', required: false, includeIfNull: false)
  final String? signature;

  @JsonKey(name: r'permissions', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItemsPermissions> permissions;

  @JsonKey(name: r'removable', required: true, includeIfNull: false)
  final bool removable;

  @JsonKey(name: r'safetyCritical', required: true, includeIfNull: false)
  final bool safetyCritical;

  @JsonKey(name: r'defaultEnabled', required: true, includeIfNull: false)
  final bool defaultEnabled;

  @JsonKey(name: r'network', required: true, includeIfNull: false)
  final PluginDirectoryResponseItemsNetwork network;

  @JsonKey(name: r'contributions', required: true, includeIfNull: false)
  final PluginDirectoryResponseItemsContributions contributions;

  @JsonKey(name: r'dependencies', required: true, includeIfNull: false)
  final PluginDirectoryResponseItemsDependencies dependencies;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItems &&
          other.id == id &&
          other.name == name &&
          other.description == description &&
          other.publisher == publisher &&
          other.tier == tier &&
          other.kind == kind &&
          other.version == version &&
          other.minAppVersion == minAppVersion &&
          other.pluginApi == pluginApi &&
          other.path == path &&
          other.sha256 == sha256 &&
          other.signature == signature &&
          other.permissions == permissions &&
          other.removable == removable &&
          other.safetyCritical == safetyCritical &&
          other.defaultEnabled == defaultEnabled &&
          other.network == network &&
          other.contributions == contributions &&
          other.dependencies == dependencies;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      description.hashCode +
      publisher.hashCode +
      tier.hashCode +
      kind.hashCode +
      version.hashCode +
      minAppVersion.hashCode +
      pluginApi.hashCode +
      path.hashCode +
      sha256.hashCode +
      signature.hashCode +
      permissions.hashCode +
      removable.hashCode +
      safetyCritical.hashCode +
      defaultEnabled.hashCode +
      network.hashCode +
      contributions.hashCode +
      dependencies.hashCode;

  factory PluginDirectoryResponseItems.fromJson(Map<String, dynamic> json) =>
      _$PluginDirectoryResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$PluginDirectoryResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PluginDirectoryResponseItemsTierEnum {
  @JsonValue(r'official')
  official(r'official'),
  @JsonValue(r'community')
  community(r'community'),
  @JsonValue(r'private')
  private(r'private'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsTierEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PluginDirectoryResponseItemsKindEnum {
  @JsonValue(r'builtin')
  builtin(r'builtin'),
  @JsonValue(r'declarative')
  declarative(r'declarative'),
  @JsonValue(r'server')
  server(r'server'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
