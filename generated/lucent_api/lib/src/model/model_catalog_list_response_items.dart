//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_catalog_list_response_items_oauth.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogListResponseItems {
  /// Returns a new [ModelCatalogListResponseItems] instance.
  ModelCatalogListResponseItems({
    required this.key,

    required this.name,

    required this.defaultBaseUrl,

    required this.apiKey,

    required this.oauth,

    required this.authMethods,

    required this.modelCount,

    required this.catalogVersion,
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
  final ModelCatalogListResponseItemsOauth? oauth;

  @JsonKey(name: r'authMethods', required: true, includeIfNull: false)
  final List<ModelCatalogListResponseItemsAuthMethodsEnum> authMethods;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'modelCount', required: true, includeIfNull: false)
  final int modelCount;

  @JsonKey(name: r'catalogVersion', required: true, includeIfNull: false)
  final String catalogVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogListResponseItems &&
          other.key == key &&
          other.name == name &&
          other.defaultBaseUrl == defaultBaseUrl &&
          other.apiKey == apiKey &&
          other.oauth == oauth &&
          other.authMethods == authMethods &&
          other.modelCount == modelCount &&
          other.catalogVersion == catalogVersion;

  @override
  int get hashCode =>
      key.hashCode +
      name.hashCode +
      (defaultBaseUrl == null ? 0 : defaultBaseUrl.hashCode) +
      apiKey.hashCode +
      (oauth == null ? 0 : oauth.hashCode) +
      authMethods.hashCode +
      modelCount.hashCode +
      catalogVersion.hashCode;

  factory ModelCatalogListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$ModelCatalogListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$ModelCatalogListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelCatalogListResponseItemsAuthMethodsEnum {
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

  const ModelCatalogListResponseItemsAuthMethodsEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
