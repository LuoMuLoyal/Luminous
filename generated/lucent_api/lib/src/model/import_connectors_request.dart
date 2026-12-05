//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/import_connectors_request_mcp_servers_value.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'import_connectors_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ImportConnectorsRequest {
  /// Returns a new [ImportConnectorsRequest] instance.
  ImportConnectorsRequest({required this.mcpServers});

  @JsonKey(name: r'mcpServers', required: true, includeIfNull: false)
  final Map<String, ImportConnectorsRequestMcpServersValue> mcpServers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportConnectorsRequest && other.mcpServers == mcpServers;

  @override
  int get hashCode => mcpServers.hashCode;

  factory ImportConnectorsRequest.fromJson(Map<String, dynamic> json) =>
      _$ImportConnectorsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ImportConnectorsRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
