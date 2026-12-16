//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_model_provider_request_connection_cloud_config.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateModelProviderRequestConnectionCloudConfig {
  /// Returns a new [CreateModelProviderRequestConnectionCloudConfig] instance.
  CreateModelProviderRequestConnectionCloudConfig({
    this.region,

    this.project,

    this.location,

    this.accountId,

    this.gatewayId,

    this.roleArn,

    this.externalId,

    this.sessionName,

    this.audience,

    this.issuer,

    this.workspaceId,

    this.tenantId,

    this.resourceEndpoint,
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

  @JsonKey(name: r'sessionName', required: false, includeIfNull: false)
  final String? sessionName;

  @JsonKey(name: r'audience', required: false, includeIfNull: false)
  final String? audience;

  @JsonKey(name: r'issuer', required: false, includeIfNull: false)
  final String? issuer;

  @JsonKey(name: r'workspaceId', required: false, includeIfNull: false)
  final String? workspaceId;

  @JsonKey(name: r'tenantId', required: false, includeIfNull: false)
  final String? tenantId;

  @JsonKey(name: r'resourceEndpoint', required: false, includeIfNull: false)
  final String? resourceEndpoint;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateModelProviderRequestConnectionCloudConfig &&
          other.region == region &&
          other.project == project &&
          other.location == location &&
          other.accountId == accountId &&
          other.gatewayId == gatewayId &&
          other.roleArn == roleArn &&
          other.externalId == externalId &&
          other.sessionName == sessionName &&
          other.audience == audience &&
          other.issuer == issuer &&
          other.workspaceId == workspaceId &&
          other.tenantId == tenantId &&
          other.resourceEndpoint == resourceEndpoint;

  @override
  int get hashCode =>
      region.hashCode +
      project.hashCode +
      location.hashCode +
      accountId.hashCode +
      gatewayId.hashCode +
      roleArn.hashCode +
      externalId.hashCode +
      sessionName.hashCode +
      audience.hashCode +
      issuer.hashCode +
      workspaceId.hashCode +
      tenantId.hashCode +
      resourceEndpoint.hashCode;

  factory CreateModelProviderRequestConnectionCloudConfig.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateModelProviderRequestConnectionCloudConfigFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateModelProviderRequestConnectionCloudConfigToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
