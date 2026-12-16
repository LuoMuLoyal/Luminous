//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_template_response_auth_options.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogTemplateResponseAuthOptions {
  /// Returns a new [ModelCatalogTemplateResponseAuthOptions] instance.
  ModelCatalogTemplateResponseAuthOptions({
    required this.method,

    required this.label,

    required this.secretFields,

    required this.configFields,
  });

  @JsonKey(
    name: r'method',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ModelCatalogTemplateResponseAuthOptionsMethodEnum.unknownDefaultOpenApi,
  )
  final ModelCatalogTemplateResponseAuthOptionsMethodEnum method;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'secretFields', required: true, includeIfNull: false)
  final List<String> secretFields;

  @JsonKey(name: r'configFields', required: true, includeIfNull: false)
  final List<String> configFields;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogTemplateResponseAuthOptions &&
          other.method == method &&
          other.label == label &&
          other.secretFields == secretFields &&
          other.configFields == configFields;

  @override
  int get hashCode =>
      method.hashCode +
      label.hashCode +
      secretFields.hashCode +
      configFields.hashCode;

  factory ModelCatalogTemplateResponseAuthOptions.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelCatalogTemplateResponseAuthOptionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelCatalogTemplateResponseAuthOptionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelCatalogTemplateResponseAuthOptionsMethodEnum {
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

  const ModelCatalogTemplateResponseAuthOptionsMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
