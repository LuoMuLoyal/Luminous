//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_connector_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateConnectorRequest {
  /// Returns a new [UpdateConnectorRequest] instance.
  UpdateConnectorRequest({
    this.displayName,

    this.enabled,

    this.toolAllowList,

    this.toolDenyList,

    this.requireConfirm,

    this.url,

    this.transport,

    this.timeoutMs,

    this.token,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(name: r'enabled', required: false, includeIfNull: false)
  final bool? enabled;

  @JsonKey(name: r'toolAllowList', required: false, includeIfNull: false)
  final List<String>? toolAllowList;

  @JsonKey(name: r'toolDenyList', required: false, includeIfNull: false)
  final List<String>? toolDenyList;

  @JsonKey(name: r'requireConfirm', required: false, includeIfNull: false)
  final bool? requireConfirm;

  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

  @JsonKey(
    name: r'transport',
    required: false,
    includeIfNull: false,
    unknownEnumValue: UpdateConnectorRequestTransportEnum.unknownDefaultOpenApi,
  )
  final UpdateConnectorRequestTransportEnum? transport;

  // minimum: 1000
  // maximum: 120000
  @JsonKey(name: r'timeoutMs', required: false, includeIfNull: false)
  final int? timeoutMs;

  @JsonKey(name: r'token', required: false, includeIfNull: false)
  final String? token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateConnectorRequest &&
          other.displayName == displayName &&
          other.enabled == enabled &&
          other.toolAllowList == toolAllowList &&
          other.toolDenyList == toolDenyList &&
          other.requireConfirm == requireConfirm &&
          other.url == url &&
          other.transport == transport &&
          other.timeoutMs == timeoutMs &&
          other.token == token;

  @override
  int get hashCode =>
      displayName.hashCode +
      enabled.hashCode +
      (toolAllowList == null ? 0 : toolAllowList.hashCode) +
      (toolDenyList == null ? 0 : toolDenyList.hashCode) +
      requireConfirm.hashCode +
      url.hashCode +
      transport.hashCode +
      (timeoutMs == null ? 0 : timeoutMs.hashCode) +
      token.hashCode;

  factory UpdateConnectorRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateConnectorRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateConnectorRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateConnectorRequestTransportEnum {
  @JsonValue(r'streamable-http')
  streamableHttp(r'streamable-http'),
  @JsonValue(r'sse')
  sse(r'sse'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UpdateConnectorRequestTransportEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
