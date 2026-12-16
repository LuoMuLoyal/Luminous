//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_provider_list_response_items_connections.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelProviderListResponseItemsConnections {
  /// Returns a new [ModelProviderListResponseItemsConnections] instance.
  ModelProviderListResponseItemsConnections({
    required this.id,

    required this.displayName,

    required this.authMethod,

    required this.status,

    required this.modelAllowList,

    required this.cloudConfig,

    required this.identitySummary,

    required this.credentialVersion,

    required this.hasCredential,

    required this.expiresAt,

    required this.lastVerifiedAt,

    required this.disconnectedAt,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(
    name: r'authMethod',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ModelProviderListResponseItemsConnectionsAuthMethodEnum
        .unknownDefaultOpenApi,
  )
  final ModelProviderListResponseItemsConnectionsAuthMethodEnum authMethod;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ModelProviderListResponseItemsConnectionsStatusEnum
        .unknownDefaultOpenApi,
  )
  final ModelProviderListResponseItemsConnectionsStatusEnum status;

  @JsonKey(name: r'modelAllowList', required: true, includeIfNull: true)
  final List<String>? modelAllowList;

  @JsonKey(name: r'cloudConfig', required: true, includeIfNull: false)
  final Map<String, String> cloudConfig;

  @JsonKey(name: r'identitySummary', required: true, includeIfNull: true)
  final String? identitySummary;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'credentialVersion', required: true, includeIfNull: false)
  final int credentialVersion;

  @JsonKey(name: r'hasCredential', required: true, includeIfNull: false)
  final bool hasCredential;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'expiresAt', required: true, includeIfNull: true)
  final String? expiresAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'lastVerifiedAt', required: true, includeIfNull: true)
  final String? lastVerifiedAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'disconnectedAt', required: true, includeIfNull: true)
  final String? disconnectedAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelProviderListResponseItemsConnections &&
          other.id == id &&
          other.displayName == displayName &&
          other.authMethod == authMethod &&
          other.status == status &&
          other.modelAllowList == modelAllowList &&
          other.cloudConfig == cloudConfig &&
          other.identitySummary == identitySummary &&
          other.credentialVersion == credentialVersion &&
          other.hasCredential == hasCredential &&
          other.expiresAt == expiresAt &&
          other.lastVerifiedAt == lastVerifiedAt &&
          other.disconnectedAt == disconnectedAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      displayName.hashCode +
      authMethod.hashCode +
      status.hashCode +
      (modelAllowList == null ? 0 : modelAllowList.hashCode) +
      cloudConfig.hashCode +
      (identitySummary == null ? 0 : identitySummary.hashCode) +
      credentialVersion.hashCode +
      hasCredential.hashCode +
      (expiresAt == null ? 0 : expiresAt.hashCode) +
      (lastVerifiedAt == null ? 0 : lastVerifiedAt.hashCode) +
      (disconnectedAt == null ? 0 : disconnectedAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory ModelProviderListResponseItemsConnections.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelProviderListResponseItemsConnectionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelProviderListResponseItemsConnectionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelProviderListResponseItemsConnectionsAuthMethodEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'api_key')
  apiKey(r'api_key'),
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'aws_access_key')
  awsAccessKey(r'aws_access_key'),
  @JsonValue(r'aws_profile')
  awsProfile(r'aws_profile'),
  @JsonValue(r'aws_assume_role')
  awsAssumeRole(r'aws_assume_role'),
  @JsonValue(r'aws_web_identity')
  awsWebIdentity(r'aws_web_identity'),
  @JsonValue(r'aws_instance_identity')
  awsInstanceIdentity(r'aws_instance_identity'),
  @JsonValue(r'gcp_service_account')
  gcpServiceAccount(r'gcp_service_account'),
  @JsonValue(r'gcp_adc')
  gcpAdc(r'gcp_adc'),
  @JsonValue(r'gcp_workload_identity')
  gcpWorkloadIdentity(r'gcp_workload_identity'),
  @JsonValue(r'azure_api_key')
  azureApiKey(r'azure_api_key'),
  @JsonValue(r'azure_identity')
  azureIdentity(r'azure_identity'),
  @JsonValue(r'cloudflare_token')
  cloudflareToken(r'cloudflare_token'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelProviderListResponseItemsConnectionsAuthMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ModelProviderListResponseItemsConnectionsStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'expired')
  expired(r'expired'),
  @JsonValue(r'needs_reauth')
  needsReauth(r'needs_reauth'),
  @JsonValue(r'disconnected')
  disconnected(r'disconnected'),
  @JsonValue(r'unavailable')
  unavailable(r'unavailable'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelProviderListResponseItemsConnectionsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
