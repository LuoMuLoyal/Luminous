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
    this.url,

    this.headers,

    this.transport,

    this.type,

    this.command,

    this.args,
  });

  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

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

  @JsonKey(
    name: r'type',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        ImportConnectorsRequestMcpServersValueTypeEnum.unknownDefaultOpenApi,
  )
  final ImportConnectorsRequestMcpServersValueTypeEnum? type;

  @JsonKey(name: r'command', required: false, includeIfNull: false)
  final String? command;

  @JsonKey(name: r'args', required: false, includeIfNull: false)
  final List<String>? args;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportConnectorsRequestMcpServersValue &&
          other.url == url &&
          other.headers == headers &&
          other.transport == transport &&
          other.type == type &&
          other.command == command &&
          other.args == args;

  @override
  int get hashCode =>
      url.hashCode +
      headers.hashCode +
      transport.hashCode +
      type.hashCode +
      command.hashCode +
      args.hashCode;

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

enum ImportConnectorsRequestMcpServersValueTypeEnum {
  @JsonValue(r'http')
  http(r'http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'stdio')
  stdio(r'stdio'),
  @JsonValue(r'local')
  local(r'local'),
  @JsonValue(r'remote')
  remote(r'remote'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ImportConnectorsRequestMcpServersValueTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
