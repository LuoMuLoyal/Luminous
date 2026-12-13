//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_probe_response_connector.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorProbeResponseConnector {
  /// Returns a new [ConnectorProbeResponseConnector] instance.
  ConnectorProbeResponseConnector({
    required this.id,

    required this.slug,

    required this.displayName,

    required this.kind,

    required this.transport,

    required this.url,

    required this.authMode,

    required this.enabled,

    required this.toolAllowList,

    required this.toolDenyList,

    required this.requireConfirm,

    required this.timeoutMs,

    required this.hasCredential,

    required this.status,

    required this.lastError,

    required this.lastProbedAt,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorProbeResponseConnectorKindEnum.unknownDefaultOpenApi,
  )
  final ConnectorProbeResponseConnectorKindEnum kind;

  @JsonKey(
    name: r'transport',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorProbeResponseConnectorTransportEnum.unknownDefaultOpenApi,
  )
  final ConnectorProbeResponseConnectorTransportEnum transport;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'authMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorProbeResponseConnectorAuthModeEnum.unknownDefaultOpenApi,
  )
  final ConnectorProbeResponseConnectorAuthModeEnum authMode;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'toolAllowList', required: true, includeIfNull: true)
  final List<String>? toolAllowList;

  @JsonKey(name: r'toolDenyList', required: true, includeIfNull: true)
  final List<String>? toolDenyList;

  @JsonKey(name: r'requireConfirm', required: true, includeIfNull: false)
  final bool requireConfirm;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'timeoutMs', required: true, includeIfNull: true)
  final int? timeoutMs;

  @JsonKey(name: r'hasCredential', required: true, includeIfNull: false)
  final bool hasCredential;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorProbeResponseConnectorStatusEnum.unknownDefaultOpenApi,
  )
  final ConnectorProbeResponseConnectorStatusEnum status;

  @JsonKey(name: r'lastError', required: true, includeIfNull: true)
  final String? lastError;

  @JsonKey(name: r'lastProbedAt', required: true, includeIfNull: true)
  final String? lastProbedAt;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorProbeResponseConnector &&
          other.id == id &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.kind == kind &&
          other.transport == transport &&
          other.url == url &&
          other.authMode == authMode &&
          other.enabled == enabled &&
          other.toolAllowList == toolAllowList &&
          other.toolDenyList == toolDenyList &&
          other.requireConfirm == requireConfirm &&
          other.timeoutMs == timeoutMs &&
          other.hasCredential == hasCredential &&
          other.status == status &&
          other.lastError == lastError &&
          other.lastProbedAt == lastProbedAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      displayName.hashCode +
      kind.hashCode +
      transport.hashCode +
      url.hashCode +
      authMode.hashCode +
      enabled.hashCode +
      (toolAllowList == null ? 0 : toolAllowList.hashCode) +
      (toolDenyList == null ? 0 : toolDenyList.hashCode) +
      requireConfirm.hashCode +
      (timeoutMs == null ? 0 : timeoutMs.hashCode) +
      hasCredential.hashCode +
      status.hashCode +
      (lastError == null ? 0 : lastError.hashCode) +
      (lastProbedAt == null ? 0 : lastProbedAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory ConnectorProbeResponseConnector.fromJson(Map<String, dynamic> json) =>
      _$ConnectorProbeResponseConnectorFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConnectorProbeResponseConnectorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorProbeResponseConnectorKindEnum {
  @JsonValue(r'mcp')
  mcp(r'mcp'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorProbeResponseConnectorKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorProbeResponseConnectorTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorProbeResponseConnectorTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorProbeResponseConnectorAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorProbeResponseConnectorAuthModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorProbeResponseConnectorStatusEnum {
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

  const ConnectorProbeResponseConnectorStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
