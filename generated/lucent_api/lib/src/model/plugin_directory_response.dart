//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/plugin_directory_response_blocked.dart';
import 'package:lucent_api/src/model/plugin_directory_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponse {
  /// Returns a new [PluginDirectoryResponse] instance.
  PluginDirectoryResponse({required this.items, required this.blocked});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseItems> items;

  /// Blocked id/version ranges the client must refuse to enable.
  @JsonKey(name: r'blocked', required: true, includeIfNull: false)
  final List<PluginDirectoryResponseBlocked> blocked;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponse &&
          other.items == items &&
          other.blocked == blocked;

  @override
  int get hashCode => items.hashCode + blocked.hashCode;

  factory PluginDirectoryResponse.fromJson(Map<String, dynamic> json) =>
      _$PluginDirectoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PluginDirectoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
