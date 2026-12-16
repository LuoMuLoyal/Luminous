//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_connector_probe_response_connector.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_connector_probe_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminConnectorProbeResponse {
  /// Returns a new [AdminConnectorProbeResponse] instance.
  AdminConnectorProbeResponse({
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
    unknownEnumValue:
        AdminConnectorProbeResponseStatusEnum.unknownDefaultOpenApi,
  )
  final AdminConnectorProbeResponseStatusEnum status;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'toolCount', required: true, includeIfNull: false)
  final int toolCount;

  @JsonKey(name: r'error', required: true, includeIfNull: true)
  final String? error;

  @JsonKey(name: r'toolsPreserved', required: true, includeIfNull: false)
  final bool toolsPreserved;

  @JsonKey(name: r'connector', required: true, includeIfNull: false)
  final AdminConnectorProbeResponseConnector connector;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminConnectorProbeResponse &&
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

  factory AdminConnectorProbeResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminConnectorProbeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminConnectorProbeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminConnectorProbeResponseStatusEnum {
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

  const AdminConnectorProbeResponseStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
