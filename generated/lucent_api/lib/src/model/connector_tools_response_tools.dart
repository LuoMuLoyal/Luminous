//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_tools_response_tools.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorToolsResponseTools {
  /// Returns a new [ConnectorToolsResponseTools] instance.
  ConnectorToolsResponseTools({
    required this.name,

    required this.description,

    required this.enabled,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorToolsResponseTools &&
          other.name == name &&
          other.description == description &&
          other.enabled == enabled;

  @override
  int get hashCode => name.hashCode + description.hashCode + enabled.hashCode;

  factory ConnectorToolsResponseTools.fromJson(Map<String, dynamic> json) =>
      _$ConnectorToolsResponseToolsFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorToolsResponseToolsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
