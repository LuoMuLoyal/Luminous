//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_model_provider_request_config.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateModelProviderRequestConfig {
  /// Returns a new [UpdateModelProviderRequestConfig] instance.
  UpdateModelProviderRequestConfig({
    this.region,

    this.project,

    this.location,

    this.accountId,

    this.gatewayId,

    this.roleArn,

    this.externalId,

    this.tenantId,

    this.resourceEndpoint,

    this.deploymentMap,

    this.apiVersion,

    this.organization,

    this.profile,

    this.issuer,

    this.audience,
  });

  @JsonKey(name: r'region', required: false, includeIfNull: false)
  final String? region;

  @JsonKey(name: r'project', required: false, includeIfNull: false)
  final String? project;

  @JsonKey(name: r'location', required: false, includeIfNull: false)
  final String? location;

  @JsonKey(name: r'accountId', required: false, includeIfNull: false)
  final String? accountId;

  @JsonKey(name: r'gatewayId', required: false, includeIfNull: false)
  final String? gatewayId;

  @JsonKey(name: r'roleArn', required: false, includeIfNull: false)
  final String? roleArn;

  @JsonKey(name: r'externalId', required: false, includeIfNull: false)
  final String? externalId;

  @JsonKey(name: r'tenantId', required: false, includeIfNull: false)
  final String? tenantId;

  @JsonKey(name: r'resourceEndpoint', required: false, includeIfNull: false)
  final String? resourceEndpoint;

  @JsonKey(name: r'deploymentMap', required: false, includeIfNull: false)
  final Map<String, String>? deploymentMap;

  @JsonKey(name: r'apiVersion', required: false, includeIfNull: false)
  final String? apiVersion;

  @JsonKey(name: r'organization', required: false, includeIfNull: false)
  final String? organization;

  @JsonKey(name: r'profile', required: false, includeIfNull: false)
  final String? profile;

  @JsonKey(name: r'issuer', required: false, includeIfNull: false)
  final String? issuer;

  @JsonKey(name: r'audience', required: false, includeIfNull: false)
  final String? audience;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateModelProviderRequestConfig &&
          other.region == region &&
          other.project == project &&
          other.location == location &&
          other.accountId == accountId &&
          other.gatewayId == gatewayId &&
          other.roleArn == roleArn &&
          other.externalId == externalId &&
          other.tenantId == tenantId &&
          other.resourceEndpoint == resourceEndpoint &&
          other.deploymentMap == deploymentMap &&
          other.apiVersion == apiVersion &&
          other.organization == organization &&
          other.profile == profile &&
          other.issuer == issuer &&
          other.audience == audience;

  @override
  int get hashCode =>
      region.hashCode +
      project.hashCode +
      location.hashCode +
      accountId.hashCode +
      gatewayId.hashCode +
      roleArn.hashCode +
      externalId.hashCode +
      tenantId.hashCode +
      resourceEndpoint.hashCode +
      deploymentMap.hashCode +
      apiVersion.hashCode +
      organization.hashCode +
      profile.hashCode +
      issuer.hashCode +
      audience.hashCode;

  factory UpdateModelProviderRequestConfig.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdateModelProviderRequestConfigFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UpdateModelProviderRequestConfigToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
