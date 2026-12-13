//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_connector_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateConnectorRequest {
  /// Returns a new [CreateConnectorRequest] instance.
  CreateConnectorRequest({
    this.catalogId,

    this.token,

    this.slug,

    this.displayName,

    this.url,

    this.transport,

    this.authMode,

    this.tokenIn,

    this.tokenName,

    this.staticHeaders,

    this.toolAllowList,

    this.toolDenyList,

    this.requireConfirm,

    this.timeoutMs,

    this.oauthAuthorizationUrl,

    this.oauthTokenUrl,

    this.oauthClientId,

    this.oauthClientSecret,

    this.oauthScopes,

    this.oauthResource,
  });

  @JsonKey(name: r'catalogId', required: false, includeIfNull: false)
  final String? catalogId;

  @JsonKey(name: r'token', required: false, includeIfNull: false)
  final String? token;

  /// Tool-name prefix, unique per user.
  @JsonKey(name: r'slug', required: false, includeIfNull: false)
  final String? slug;

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

  @JsonKey(
    name: r'transport',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CreateConnectorRequestTransportEnum.unknownDefaultOpenApi,
  )
  final CreateConnectorRequestTransportEnum? transport;

  @JsonKey(
    name: r'authMode',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CreateConnectorRequestAuthModeEnum.unknownDefaultOpenApi,
  )
  final CreateConnectorRequestAuthModeEnum? authMode;

  @JsonKey(
    name: r'tokenIn',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CreateConnectorRequestTokenInEnum.unknownDefaultOpenApi,
  )
  final CreateConnectorRequestTokenInEnum? tokenIn;

  @JsonKey(name: r'tokenName', required: false, includeIfNull: false)
  final String? tokenName;

  /// Non-secret request headers.
  @JsonKey(name: r'staticHeaders', required: false, includeIfNull: false)
  final Map<String, String>? staticHeaders;

  @JsonKey(name: r'toolAllowList', required: false, includeIfNull: false)
  final List<String>? toolAllowList;

  @JsonKey(name: r'toolDenyList', required: false, includeIfNull: false)
  final List<String>? toolDenyList;

  @JsonKey(name: r'requireConfirm', required: false, includeIfNull: false)
  final bool? requireConfirm;

  // minimum: 1000
  // maximum: 120000
  @JsonKey(name: r'timeoutMs', required: false, includeIfNull: false)
  final int? timeoutMs;

  @JsonKey(
    name: r'oauthAuthorizationUrl',
    required: false,
    includeIfNull: false,
  )
  final String? oauthAuthorizationUrl;

  @JsonKey(name: r'oauthTokenUrl', required: false, includeIfNull: false)
  final String? oauthTokenUrl;

  @JsonKey(name: r'oauthClientId', required: false, includeIfNull: false)
  final String? oauthClientId;

  @JsonKey(name: r'oauthClientSecret', required: false, includeIfNull: false)
  final String? oauthClientSecret;

  @JsonKey(name: r'oauthScopes', required: false, includeIfNull: false)
  final List<String>? oauthScopes;

  @JsonKey(name: r'oauthResource', required: false, includeIfNull: false)
  final String? oauthResource;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateConnectorRequest &&
          other.catalogId == catalogId &&
          other.token == token &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.url == url &&
          other.transport == transport &&
          other.authMode == authMode &&
          other.tokenIn == tokenIn &&
          other.tokenName == tokenName &&
          other.staticHeaders == staticHeaders &&
          other.toolAllowList == toolAllowList &&
          other.toolDenyList == toolDenyList &&
          other.requireConfirm == requireConfirm &&
          other.timeoutMs == timeoutMs &&
          other.oauthAuthorizationUrl == oauthAuthorizationUrl &&
          other.oauthTokenUrl == oauthTokenUrl &&
          other.oauthClientId == oauthClientId &&
          other.oauthClientSecret == oauthClientSecret &&
          other.oauthScopes == oauthScopes &&
          other.oauthResource == oauthResource;

  @override
  int get hashCode =>
      catalogId.hashCode +
      token.hashCode +
      slug.hashCode +
      displayName.hashCode +
      url.hashCode +
      transport.hashCode +
      authMode.hashCode +
      tokenIn.hashCode +
      tokenName.hashCode +
      staticHeaders.hashCode +
      (toolAllowList == null ? 0 : toolAllowList.hashCode) +
      (toolDenyList == null ? 0 : toolDenyList.hashCode) +
      requireConfirm.hashCode +
      (timeoutMs == null ? 0 : timeoutMs.hashCode) +
      oauthAuthorizationUrl.hashCode +
      oauthTokenUrl.hashCode +
      oauthClientId.hashCode +
      oauthClientSecret.hashCode +
      oauthScopes.hashCode +
      oauthResource.hashCode;

  factory CreateConnectorRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateConnectorRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateConnectorRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateConnectorRequestTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateConnectorRequestTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CreateConnectorRequestAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateConnectorRequestAuthModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CreateConnectorRequestTokenInEnum {
  @JsonValue(r'header')
  header(r'header'),
  @JsonValue(r'query')
  query(r'query'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateConnectorRequestTokenInEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
