//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_connector_probe_response_connector.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminConnectorProbeResponseConnector {
  /// Returns a new [AdminConnectorProbeResponseConnector] instance.
  AdminConnectorProbeResponseConnector({
    required this.id,

    required this.userId,

    required this.userEmail,

    required this.slug,

    required this.displayName,

    required this.transport,

    required this.url,

    required this.authMode,

    required this.enabled,

    required this.status,

    required this.lastError,

    required this.lastProbedAt,

    required this.hasCredential,

    required this.toolCount,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'userEmail', required: true, includeIfNull: true)
  final String? userEmail;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'transport', required: true, includeIfNull: false)
  final String transport;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'authMode', required: true, includeIfNull: false)
  final String authMode;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminConnectorProbeResponseConnectorStatusEnum.unknownDefaultOpenApi,
  )
  final AdminConnectorProbeResponseConnectorStatusEnum status;

  @JsonKey(name: r'lastError', required: true, includeIfNull: true)
  final String? lastError;

  @JsonKey(name: r'lastProbedAt', required: true, includeIfNull: true)
  final DateTime? lastProbedAt;

  @JsonKey(name: r'hasCredential', required: true, includeIfNull: false)
  final bool hasCredential;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'toolCount', required: true, includeIfNull: false)
  final int toolCount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminConnectorProbeResponseConnector &&
          other.id == id &&
          other.userId == userId &&
          other.userEmail == userEmail &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.transport == transport &&
          other.url == url &&
          other.authMode == authMode &&
          other.enabled == enabled &&
          other.status == status &&
          other.lastError == lastError &&
          other.lastProbedAt == lastProbedAt &&
          other.hasCredential == hasCredential &&
          other.toolCount == toolCount &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      userId.hashCode +
      (userEmail == null ? 0 : userEmail.hashCode) +
      slug.hashCode +
      displayName.hashCode +
      transport.hashCode +
      url.hashCode +
      authMode.hashCode +
      enabled.hashCode +
      status.hashCode +
      (lastError == null ? 0 : lastError.hashCode) +
      (lastProbedAt == null ? 0 : lastProbedAt.hashCode) +
      hasCredential.hashCode +
      toolCount.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory AdminConnectorProbeResponseConnector.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminConnectorProbeResponseConnectorFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminConnectorProbeResponseConnectorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminConnectorProbeResponseConnectorStatusEnum {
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

  const AdminConnectorProbeResponseConnectorStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
