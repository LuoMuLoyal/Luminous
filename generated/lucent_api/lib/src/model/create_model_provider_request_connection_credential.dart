//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_model_provider_request_connection_credential.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateModelProviderRequestConnectionCredential {
  /// Returns a new [CreateModelProviderRequestConnectionCredential] instance.
  CreateModelProviderRequestConnectionCredential({
    this.apiKey,

    this.headers,

    this.accessToken,

    this.refreshToken,

    this.tokenType,

    this.idToken,

    this.clientId,

    this.clientSecret,

    this.accessKeyId,

    this.secretAccessKey,

    this.sessionToken,

    this.serviceAccountJson,

    this.profileName,

    this.roleArn,

    this.externalId,

    this.webIdentityToken,

    this.federationToken,

    this.subjectToken,

    this.tenantId,

    this.clientAssertion,

    this.expiresAt,

    this.sourceAccessKeyId,

    this.sourceSecretAccessKey,

    this.sourceSessionToken,

    this.sourceRefreshToken,

    this.sourceClientId,

    this.sourceClientSecret,
  });

  @JsonKey(name: r'apiKey', required: false, includeIfNull: false)
  final String? apiKey;

  @JsonKey(name: r'headers', required: false, includeIfNull: false)
  final Map<String, String>? headers;

  @JsonKey(name: r'accessToken', required: false, includeIfNull: false)
  final String? accessToken;

  @JsonKey(name: r'refreshToken', required: false, includeIfNull: false)
  final String? refreshToken;

  @JsonKey(name: r'tokenType', required: false, includeIfNull: false)
  final String? tokenType;

  @JsonKey(name: r'idToken', required: false, includeIfNull: false)
  final String? idToken;

  @JsonKey(name: r'clientId', required: false, includeIfNull: false)
  final String? clientId;

  @JsonKey(name: r'clientSecret', required: false, includeIfNull: false)
  final String? clientSecret;

  @JsonKey(name: r'accessKeyId', required: false, includeIfNull: false)
  final String? accessKeyId;

  @JsonKey(name: r'secretAccessKey', required: false, includeIfNull: false)
  final String? secretAccessKey;

  @JsonKey(name: r'sessionToken', required: false, includeIfNull: false)
  final String? sessionToken;

  @JsonKey(name: r'serviceAccountJson', required: false, includeIfNull: false)
  final String? serviceAccountJson;

  @JsonKey(name: r'profileName', required: false, includeIfNull: false)
  final String? profileName;

  @JsonKey(name: r'roleArn', required: false, includeIfNull: false)
  final String? roleArn;

  @JsonKey(name: r'externalId', required: false, includeIfNull: false)
  final String? externalId;

  @JsonKey(name: r'webIdentityToken', required: false, includeIfNull: false)
  final String? webIdentityToken;

  @JsonKey(name: r'federationToken', required: false, includeIfNull: false)
  final String? federationToken;

  @JsonKey(name: r'subjectToken', required: false, includeIfNull: false)
  final String? subjectToken;

  @JsonKey(name: r'tenantId', required: false, includeIfNull: false)
  final String? tenantId;

  @JsonKey(name: r'clientAssertion', required: false, includeIfNull: false)
  final String? clientAssertion;

  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final num? expiresAt;

  @JsonKey(name: r'sourceAccessKeyId', required: false, includeIfNull: false)
  final String? sourceAccessKeyId;

  @JsonKey(
    name: r'sourceSecretAccessKey',
    required: false,
    includeIfNull: false,
  )
  final String? sourceSecretAccessKey;

  @JsonKey(name: r'sourceSessionToken', required: false, includeIfNull: false)
  final String? sourceSessionToken;

  @JsonKey(name: r'sourceRefreshToken', required: false, includeIfNull: false)
  final String? sourceRefreshToken;

  @JsonKey(name: r'sourceClientId', required: false, includeIfNull: false)
  final String? sourceClientId;

  @JsonKey(name: r'sourceClientSecret', required: false, includeIfNull: false)
  final String? sourceClientSecret;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateModelProviderRequestConnectionCredential &&
          other.apiKey == apiKey &&
          other.headers == headers &&
          other.accessToken == accessToken &&
          other.refreshToken == refreshToken &&
          other.tokenType == tokenType &&
          other.idToken == idToken &&
          other.clientId == clientId &&
          other.clientSecret == clientSecret &&
          other.accessKeyId == accessKeyId &&
          other.secretAccessKey == secretAccessKey &&
          other.sessionToken == sessionToken &&
          other.serviceAccountJson == serviceAccountJson &&
          other.profileName == profileName &&
          other.roleArn == roleArn &&
          other.externalId == externalId &&
          other.webIdentityToken == webIdentityToken &&
          other.federationToken == federationToken &&
          other.subjectToken == subjectToken &&
          other.tenantId == tenantId &&
          other.clientAssertion == clientAssertion &&
          other.expiresAt == expiresAt &&
          other.sourceAccessKeyId == sourceAccessKeyId &&
          other.sourceSecretAccessKey == sourceSecretAccessKey &&
          other.sourceSessionToken == sourceSessionToken &&
          other.sourceRefreshToken == sourceRefreshToken &&
          other.sourceClientId == sourceClientId &&
          other.sourceClientSecret == sourceClientSecret;

  @override
  int get hashCode =>
      apiKey.hashCode +
      headers.hashCode +
      accessToken.hashCode +
      refreshToken.hashCode +
      tokenType.hashCode +
      idToken.hashCode +
      clientId.hashCode +
      clientSecret.hashCode +
      accessKeyId.hashCode +
      secretAccessKey.hashCode +
      sessionToken.hashCode +
      serviceAccountJson.hashCode +
      profileName.hashCode +
      roleArn.hashCode +
      externalId.hashCode +
      webIdentityToken.hashCode +
      federationToken.hashCode +
      subjectToken.hashCode +
      tenantId.hashCode +
      clientAssertion.hashCode +
      expiresAt.hashCode +
      sourceAccessKeyId.hashCode +
      sourceSecretAccessKey.hashCode +
      sourceSessionToken.hashCode +
      sourceRefreshToken.hashCode +
      sourceClientId.hashCode +
      sourceClientSecret.hashCode;

  factory CreateModelProviderRequestConnectionCredential.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateModelProviderRequestConnectionCredentialFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateModelProviderRequestConnectionCredentialToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
