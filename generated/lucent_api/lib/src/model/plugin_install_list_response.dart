//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/plugin_install_list_response_items.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_install_list_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginInstallListResponse {
  /// Returns a new [PluginInstallListResponse] instance.
  PluginInstallListResponse({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<PluginInstallListResponseItems> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginInstallListResponse && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory PluginInstallListResponse.fromJson(Map<String, dynamic> json) =>
      _$PluginInstallListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PluginInstallListResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
