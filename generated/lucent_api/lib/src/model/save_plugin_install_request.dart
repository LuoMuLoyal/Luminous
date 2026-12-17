//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_plugin_install_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavePluginInstallRequest {
  /// Returns a new [SavePluginInstallRequest] instance.
  SavePluginInstallRequest({
    required this.version,

    required this.enabled,

    this.ifVersion,
  });

  /// Installed plugin version (semver).
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  /// Whether the plugin is enabled for this user.
  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  /// Revision the client last read. Omit or send null for an unconditional write.
  // minimum: 1
  // maximum: 9007199254740991
  @JsonKey(name: r'ifVersion', required: false, includeIfNull: false)
  final int? ifVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavePluginInstallRequest &&
          other.version == version &&
          other.enabled == enabled &&
          other.ifVersion == ifVersion;

  @override
  int get hashCode =>
      version.hashCode +
      enabled.hashCode +
      (ifVersion == null ? 0 : ifVersion.hashCode);

  factory SavePluginInstallRequest.fromJson(Map<String, dynamic> json) =>
      _$SavePluginInstallRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SavePluginInstallRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
