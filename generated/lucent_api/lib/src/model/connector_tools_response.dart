//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_tools_response_tools.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_tools_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorToolsResponse {
  /// Returns a new [ConnectorToolsResponse] instance.
  ConnectorToolsResponse({required this.tools});

  @JsonKey(name: r'tools', required: true, includeIfNull: false)
  final List<ConnectorToolsResponseTools> tools;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorToolsResponse && other.tools == tools;

  @override
  int get hashCode => tools.hashCode;

  factory ConnectorToolsResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorToolsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorToolsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
