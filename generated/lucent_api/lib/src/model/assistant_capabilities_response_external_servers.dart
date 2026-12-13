//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/assistant_capabilities_response_external_servers_tools.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response_external_servers.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponseExternalServers {
  /// Returns a new [AssistantCapabilitiesResponseExternalServers] instance.
  AssistantCapabilitiesResponseExternalServers({
    required this.slug,

    required this.displayName,

    required this.status,

    required this.tools,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AssistantCapabilitiesResponseExternalServersStatusEnum
        .unknownDefaultOpenApi,
  )
  final AssistantCapabilitiesResponseExternalServersStatusEnum status;

  @JsonKey(name: r'tools', required: true, includeIfNull: false)
  final List<AssistantCapabilitiesResponseExternalServersTools> tools;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponseExternalServers &&
          other.slug == slug &&
          other.displayName == displayName &&
          other.status == status &&
          other.tools == tools;

  @override
  int get hashCode =>
      slug.hashCode + displayName.hashCode + status.hashCode + tools.hashCode;

  factory AssistantCapabilitiesResponseExternalServers.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantCapabilitiesResponseExternalServersFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantCapabilitiesResponseExternalServersToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AssistantCapabilitiesResponseExternalServersStatusEnum {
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

  const AssistantCapabilitiesResponseExternalServersStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
