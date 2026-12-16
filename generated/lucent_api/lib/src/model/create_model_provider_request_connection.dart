//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/create_model_provider_request_connection_cloud_config.dart';
import 'package:lucent_api/src/model/create_model_provider_request_connection_credential.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_model_provider_request_connection.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateModelProviderRequestConnection {
  /// Returns a new [CreateModelProviderRequestConnection] instance.
  CreateModelProviderRequestConnection({
    this.displayName,

    required this.authMethod,

    this.modelAllowList,

    this.cloudConfig,

    this.credential,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(
    name: r'authMethod',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CreateModelProviderRequestConnectionAuthMethodEnum
        .unknownDefaultOpenApi,
  )
  final CreateModelProviderRequestConnectionAuthMethodEnum authMethod;

  @JsonKey(name: r'modelAllowList', required: false, includeIfNull: false)
  final List<String>? modelAllowList;

  @JsonKey(name: r'cloudConfig', required: false, includeIfNull: false)
  final CreateModelProviderRequestConnectionCloudConfig? cloudConfig;

  @JsonKey(name: r'credential', required: false, includeIfNull: false)
  final CreateModelProviderRequestConnectionCredential? credential;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateModelProviderRequestConnection &&
          other.displayName == displayName &&
          other.authMethod == authMethod &&
          other.modelAllowList == modelAllowList &&
          other.cloudConfig == cloudConfig &&
          other.credential == credential;

  @override
  int get hashCode =>
      displayName.hashCode +
      authMethod.hashCode +
      (modelAllowList == null ? 0 : modelAllowList.hashCode) +
      cloudConfig.hashCode +
      credential.hashCode;

  factory CreateModelProviderRequestConnection.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateModelProviderRequestConnectionFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateModelProviderRequestConnectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateModelProviderRequestConnectionAuthMethodEnum {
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

  const CreateModelProviderRequestConnectionAuthMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
