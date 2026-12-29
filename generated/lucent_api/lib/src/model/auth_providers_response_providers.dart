//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_providers_response_providers.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthProvidersResponseProviders {
  /// Returns a new [AuthProvidersResponseProviders] instance.
  AuthProvidersResponseProviders({required this.id, required this.kind});

  /// OIDC provider id
  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AuthProvidersResponseProvidersIdEnum.unknownDefaultOpenApi,
  )
  final AuthProvidersResponseProvidersIdEnum id;

  /// Login category: social OAuth aggregate or passkey
  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AuthProvidersResponseProvidersKindEnum.unknownDefaultOpenApi,
  )
  final AuthProvidersResponseProvidersKindEnum kind;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthProvidersResponseProviders &&
          other.id == id &&
          other.kind == kind;

  @override
  int get hashCode => id.hashCode + kind.hashCode;

  factory AuthProvidersResponseProviders.fromJson(Map<String, dynamic> json) =>
      _$AuthProvidersResponseProvidersFromJson(json);

  Map<String, dynamic> toJson() => _$AuthProvidersResponseProvidersToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// OIDC provider id
enum AuthProvidersResponseProvidersIdEnum {
  @JsonValue(r'logto')
  logto(r'logto'),
  @JsonValue(r'pocket-id')
  pocketId(r'pocket-id'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AuthProvidersResponseProvidersIdEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Login category: social OAuth aggregate or passkey
enum AuthProvidersResponseProvidersKindEnum {
  @JsonValue(r'oauth')
  oauth(r'oauth'),
  @JsonValue(r'passkey')
  passkey(r'passkey'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AuthProvidersResponseProvidersKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
