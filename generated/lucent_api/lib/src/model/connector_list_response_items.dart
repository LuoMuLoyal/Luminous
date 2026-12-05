//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorListResponseItems {
  /// Returns a new [ConnectorListResponseItems] instance.
  ConnectorListResponseItems({
    required this.id,

    required this.slug,

    required this.displayName,

    required this.kind,

    required this.transport,

    required this.url,

    required this.authMode,

    required this.enabled,

    required this.toolAllowList,

    required this.requireConfirm,

    required this.status,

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
    unknownEnumValue: ConnectorListResponseItemsKindEnum.unknownDefaultOpenApi,
  )
  final ConnectorListResponseItemsKindEnum kind;

  @JsonKey(
    name: r'transport',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorListResponseItemsTransportEnum.unknownDefaultOpenApi,
  )
  final ConnectorListResponseItemsTransportEnum transport;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'authMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorListResponseItemsAuthModeEnum.unknownDefaultOpenApi,
  )
  final ConnectorListResponseItemsAuthModeEnum authMode;

  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(name: r'toolAllowList', required: true, includeIfNull: true)
  final List<String>? toolAllowList;

  @JsonKey(name: r'requireConfirm', required: true, includeIfNull: false)
  final bool requireConfirm;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorListResponseItemsStatusEnum.unknownDefaultOpenApi,
  )
  final ConnectorListResponseItemsStatusEnum status;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorListResponseItems &&
          other.id == id &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.kind == kind &&
          other.transport == transport &&
          other.url == url &&
          other.authMode == authMode &&
          other.enabled == enabled &&
          other.toolAllowList == toolAllowList &&
          other.requireConfirm == requireConfirm &&
          other.status == status &&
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
      requireConfirm.hashCode +
      status.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory ConnectorListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ConnectorListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorListResponseItemsKindEnum {
  @JsonValue(r'mcp')
  mcp(r'mcp'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorListResponseItemsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorListResponseItemsTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorListResponseItemsTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorListResponseItemsAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorListResponseItemsAuthModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorListResponseItemsStatusEnum {
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'unreachable')
  unreachable(r'unreachable'),
  @JsonValue(r'auth_expired')
  authExpired(r'auth_expired'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorListResponseItemsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
