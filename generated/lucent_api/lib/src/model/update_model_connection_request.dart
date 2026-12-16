//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/update_model_connection_request_credential.dart';
import 'package:lucent_api/src/model/update_model_connection_request_cloud_config.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_model_connection_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateModelConnectionRequest {
  /// Returns a new [UpdateModelConnectionRequest] instance.
  UpdateModelConnectionRequest({
    this.displayName,

    this.authMethod,

    this.modelAllowList,

    this.cloudConfig,

    this.credential,

    this.clearCredential,
  });

  @JsonKey(name: r'displayName', required: false, includeIfNull: false)
  final String? displayName;

  @JsonKey(
    name: r'authMethod',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        UpdateModelConnectionRequestAuthMethodEnum.unknownDefaultOpenApi,
  )
  final UpdateModelConnectionRequestAuthMethodEnum? authMethod;

  @JsonKey(name: r'modelAllowList', required: false, includeIfNull: false)
  final List<String>? modelAllowList;

  @JsonKey(name: r'cloudConfig', required: false, includeIfNull: false)
  final UpdateModelConnectionRequestCloudConfig? cloudConfig;

  @JsonKey(name: r'credential', required: false, includeIfNull: false)
  final UpdateModelConnectionRequestCredential? credential;

  @JsonKey(name: r'clearCredential', required: false, includeIfNull: false)
  final bool? clearCredential;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateModelConnectionRequest &&
          other.displayName == displayName &&
          other.authMethod == authMethod &&
          other.modelAllowList == modelAllowList &&
          other.cloudConfig == cloudConfig &&
          other.credential == credential &&
          other.clearCredential == clearCredential;

  @override
  int get hashCode =>
      displayName.hashCode +
      authMethod.hashCode +
      (modelAllowList == null ? 0 : modelAllowList.hashCode) +
      cloudConfig.hashCode +
      credential.hashCode +
      clearCredential.hashCode;

  factory UpdateModelConnectionRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateModelConnectionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateModelConnectionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateModelConnectionRequestAuthMethodEnum {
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

  const UpdateModelConnectionRequestAuthMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
