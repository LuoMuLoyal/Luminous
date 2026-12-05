//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_catalog_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorCatalogResponseItems {
  /// Returns a new [ConnectorCatalogResponseItems] instance.
  ConnectorCatalogResponseItems({
    required this.id,

    required this.slug,

    required this.displayName,

    required this.description,

    required this.transport,

    required this.url,

    required this.authMode,

    required this.tokenIn,

    required this.tokenName,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'description', required: true, includeIfNull: false)
  final String description;

  @JsonKey(
    name: r'transport',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorCatalogResponseItemsTransportEnum.unknownDefaultOpenApi,
  )
  final ConnectorCatalogResponseItemsTransportEnum transport;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'authMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorCatalogResponseItemsAuthModeEnum.unknownDefaultOpenApi,
  )
  final ConnectorCatalogResponseItemsAuthModeEnum authMode;

  @JsonKey(
    name: r'tokenIn',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConnectorCatalogResponseItemsTokenInEnum.unknownDefaultOpenApi,
  )
  final ConnectorCatalogResponseItemsTokenInEnum tokenIn;

  @JsonKey(name: r'tokenName', required: true, includeIfNull: false)
  final String tokenName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectorCatalogResponseItems &&
          other.id == id &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.description == description &&
          other.transport == transport &&
          other.url == url &&
          other.authMode == authMode &&
          other.tokenIn == tokenIn &&
          other.tokenName == tokenName;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      displayName.hashCode +
      description.hashCode +
      transport.hashCode +
      url.hashCode +
      authMode.hashCode +
      tokenIn.hashCode +
      tokenName.hashCode;

  factory ConnectorCatalogResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ConnectorCatalogResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorCatalogResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConnectorCatalogResponseItemsTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorCatalogResponseItemsTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorCatalogResponseItemsAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorCatalogResponseItemsAuthModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConnectorCatalogResponseItemsTokenInEnum {
  @JsonValue(r'header')
  header(r'header'),
  @JsonValue(r'query')
  query(r'query'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConnectorCatalogResponseItemsTokenInEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
