//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_blocked.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseBlocked {
  /// Returns a new [PluginDirectoryResponseBlocked] instance.
  PluginDirectoryResponseBlocked({
    required this.id,

    required this.versions,

    required this.reason,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'versions', required: true, includeIfNull: false)
  final String versions;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseBlocked &&
          other.id == id &&
          other.versions == versions &&
          other.reason == reason;

  @override
  int get hashCode => id.hashCode + versions.hashCode + reason.hashCode;

  factory PluginDirectoryResponseBlocked.fromJson(Map<String, dynamic> json) =>
      _$PluginDirectoryResponseBlockedFromJson(json);

  Map<String, dynamic> toJson() => _$PluginDirectoryResponseBlockedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
