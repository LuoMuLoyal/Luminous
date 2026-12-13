//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/connector_probe_response_connector.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_probe_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorProbeResponse {
  /// Returns a new [ConnectorProbeResponse] instance.
  ConnectorProbeResponse({
    required this.ok,

    required this.status,

    required this.toolCount,

    required this.error,

    required this.toolsPreserved,

    required this.connector,
  });

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ConnectorProbeResponseStatusEnum.unknownDefaultOpenApi,
  )
  final ConnectorProbeResponseStatusEnum status;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'toolCount', required: true, includeIfNull: false)
  final int toolCount;

  @JsonKey(name: r'error', required: true, includeIfNull: true)
  final String? error;

  @JsonKey(name: r'toolsPreserved', required: true, includeIfNull: false)
  final bool toolsPreserved;

  @JsonKey(name: r'connector', required: true, includeIfNull: false)
  final ConnectorProbeResponseConnector connector;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorProbeResponse &&
          other.ok == ok &&
          other.status == status &&
          other.toolCount == toolCount &&
          other.error == error &&
          other.toolsPreserved == toolsPreserved &&
          other.connector == connector;

  @override
  int get hashCode =>
      ok.hashCode +
      status.hashCode +
      toolCount.hashCode +
      (error == null ? 0 : error.hashCode) +
      toolsPreserved.hashCode +
      connector.hashCode;

  factory ConnectorProbeResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectorProbeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorProbeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorProbeResponseStatusEnum {
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'unreachable')
  unreachable(r'unreachable'),
  @JsonValue(r'auth_expired')
  authExpired(r'auth_expired'),
  @JsonValue(r'needs_auth')
  needsAuth(r'needs_auth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorProbeResponseStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
