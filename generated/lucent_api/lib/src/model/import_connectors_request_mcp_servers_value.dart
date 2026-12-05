//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'import_connectors_request_mcp_servers_value.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ImportConnectorsRequestMcpServersValue {
  /// Returns a new [ImportConnectorsRequestMcpServersValue] instance.
  ImportConnectorsRequestMcpServersValue({
    required this.url,

    this.headers,

    this.transport,
  });

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  /// Non-secret request headers.
  @JsonKey(name: r'headers', required: false, includeIfNull: false)
  final Map<String, String>? headers;

  @JsonKey(
    name: r'transport',
    required: false,
    includeIfNull: false,
    unknownEnumValue: ImportConnectorsRequestMcpServersValueTransportEnum
        .unknownDefaultOpenApi,
  )
  final ImportConnectorsRequestMcpServersValueTransportEnum? transport;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportConnectorsRequestMcpServersValue &&
          other.url == url &&
          other.headers == headers &&
          other.transport == transport;

  @override
  int get hashCode => url.hashCode + headers.hashCode + transport.hashCode;

  factory ImportConnectorsRequestMcpServersValue.fromJson(
    Map<String, dynamic> json,
  ) => _$ImportConnectorsRequestMcpServersValueFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ImportConnectorsRequestMcpServersValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ImportConnectorsRequestMcpServersValueTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ImportConnectorsRequestMcpServersValueTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
