//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_export_response_mcp_servers_value.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorExportResponseMcpServersValue {
  /// Returns a new [ConnectorExportResponseMcpServersValue] instance.
  ConnectorExportResponseMcpServersValue({required this.url, this.transport});

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'transport',
    required: false,
    includeIfNull: false,
    unknownEnumValue: ConnectorExportResponseMcpServersValueTransportEnum
        .unknownDefaultOpenApi,
  )
  final ConnectorExportResponseMcpServersValueTransportEnum? transport;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorExportResponseMcpServersValue &&
          other.url == url &&
          other.transport == transport;

  @override
  int get hashCode => url.hashCode + transport.hashCode;

  factory ConnectorExportResponseMcpServersValue.fromJson(
    Map<String, dynamic> json,
  ) => _$ConnectorExportResponseMcpServersValueFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConnectorExportResponseMcpServersValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorExportResponseMcpServersValueTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorExportResponseMcpServersValueTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
