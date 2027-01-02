//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plugin_directory_response_items_contributions_connectors.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PluginDirectoryResponseItemsContributionsConnectors {
  /// Returns a new [PluginDirectoryResponseItemsContributionsConnectors] instance.
  PluginDirectoryResponseItemsContributionsConnectors({
    required this.slug,

    required this.displayName,

    required this.url,

    required this.authMode,

    this.transport,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(
    name: r'authMode',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum
            .unknownDefaultOpenApi,
  )
  final PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum
  authMode;

  @JsonKey(
    name: r'transport',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        PluginDirectoryResponseItemsContributionsConnectorsTransportEnum
            .unknownDefaultOpenApi,
  )
  final PluginDirectoryResponseItemsContributionsConnectorsTransportEnum?
  transport;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDirectoryResponseItemsContributionsConnectors &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.url == url &&
          other.authMode == authMode &&
          other.transport == transport;

  @override
  int get hashCode =>
      slug.hashCode +
      displayName.hashCode +
      url.hashCode +
      authMode.hashCode +
      transport.hashCode;

  factory PluginDirectoryResponseItemsContributionsConnectors.fromJson(
    Map<String, dynamic> json,
  ) => _$PluginDirectoryResponseItemsContributionsConnectorsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PluginDirectoryResponseItemsContributionsConnectorsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'token')
  token(r'token'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsContributionsConnectorsAuthModeEnum(
    this.value,
  );

  final String value;

  @override
  String toString() => value;
}

enum PluginDirectoryResponseItemsContributionsConnectorsTransportEnum {
  @JsonValue(r'streamableHttp')
  streamableHttp(r'streamableHttp'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PluginDirectoryResponseItemsContributionsConnectorsTransportEnum(
    this.value,
  );

  final String value;

  @override
  String toString() => value;
}
