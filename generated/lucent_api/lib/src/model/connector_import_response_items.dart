//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_import_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorImportResponseItems {
  /// Returns a new [ConnectorImportResponseItems] instance.
  ConnectorImportResponseItems({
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
        ConnectorImportResponseItemsKindEnum.unknownDefaultOpenApi,
  )
  final ConnectorImportResponseItemsKindEnum kind;

  @JsonKey(
    name: r'transport',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorImportResponseItemsTransportEnum.unknownDefaultOpenApi,
  )
  final ConnectorImportResponseItemsTransportEnum transport;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'authMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorImportResponseItemsAuthModeEnum.unknownDefaultOpenApi,
  )
  final ConnectorImportResponseItemsAuthModeEnum authMode;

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
        ConnectorImportResponseItemsStatusEnum.unknownDefaultOpenApi,
  )
  final ConnectorImportResponseItemsStatusEnum status;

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
      other is ConnectorImportResponseItems &&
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

  factory ConnectorImportResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ConnectorImportResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorImportResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorImportResponseItemsKindEnum {
  @JsonValue(r'mcp')
  mcp(r'mcp'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorImportResponseItemsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorImportResponseItemsTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorImportResponseItemsTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorImportResponseItemsAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorImportResponseItemsAuthModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorImportResponseItemsStatusEnum {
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

  const ConnectorImportResponseItemsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
