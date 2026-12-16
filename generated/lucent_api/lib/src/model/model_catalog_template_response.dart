//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_catalog_template_response_oauth.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_auth_options.dart';
import 'package:lucent_api/src/model/model_catalog_template_response_models.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_template_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogTemplateResponse {
  /// Returns a new [ModelCatalogTemplateResponse] instance.
  ModelCatalogTemplateResponse({
    required this.key,

    required this.name,

    required this.defaultBaseUrl,

    required this.apiKey,

    required this.oauth,

    required this.authMethods,

    required this.modelCount,

    required this.catalogVersion,

    required this.authOptions,

    required this.configFields,

    required this.models,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'defaultBaseUrl', required: true, includeIfNull: true)
  final String? defaultBaseUrl;

  @JsonKey(name: r'apiKey', required: true, includeIfNull: false)
  final bool apiKey;

  @JsonKey(name: r'oauth', required: true, includeIfNull: true)
  final ModelCatalogTemplateResponseOauth? oauth;

  @JsonKey(name: r'authMethods', required: true, includeIfNull: false)
  final List<ModelCatalogTemplateResponseAuthMethodsEnum> authMethods;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'modelCount', required: true, includeIfNull: false)
  final int modelCount;

  @JsonKey(name: r'catalogVersion', required: true, includeIfNull: false)
  final String catalogVersion;

  @JsonKey(name: r'authOptions', required: true, includeIfNull: false)
  final List<ModelCatalogTemplateResponseAuthOptions> authOptions;

  @JsonKey(name: r'configFields', required: true, includeIfNull: false)
  final List<String> configFields;

  @JsonKey(name: r'models', required: true, includeIfNull: false)
  final List<ModelCatalogTemplateResponseModels> models;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogTemplateResponse &&
          other.key == key &&
          other.name == name &&
          other.defaultBaseUrl == defaultBaseUrl &&
          other.apiKey == apiKey &&
          other.oauth == oauth &&
          other.authMethods == authMethods &&
          other.modelCount == modelCount &&
          other.catalogVersion == catalogVersion &&
          other.authOptions == authOptions &&
          other.configFields == configFields &&
          other.models == models;

  @override
  int get hashCode =>
      key.hashCode +
      name.hashCode +
      (defaultBaseUrl == null ? 0 : defaultBaseUrl.hashCode) +
      apiKey.hashCode +
      (oauth == null ? 0 : oauth.hashCode) +
      authMethods.hashCode +
      modelCount.hashCode +
      catalogVersion.hashCode +
      authOptions.hashCode +
      configFields.hashCode +
      models.hashCode;

  factory ModelCatalogTemplateResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelCatalogTemplateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelCatalogTemplateResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelCatalogTemplateResponseAuthMethodsEnum {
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

  const ModelCatalogTemplateResponseAuthMethodsEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
