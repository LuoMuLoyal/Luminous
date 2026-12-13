//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_export_response_mcp_servers_value.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_export_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorExportResponse {
  /// Returns a new [ConnectorExportResponse] instance.
  ConnectorExportResponse({required this.mcpServers});

  @JsonKey(name: r'mcpServers', required: true, includeIfNull: false)
  final Map<String, ConnectorExportResponseMcpServersValue> mcpServers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorExportResponse && other.mcpServers == mcpServers;

  @override
  int get hashCode => mcpServers.hashCode;

  factory ConnectorExportResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorExportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorExportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
