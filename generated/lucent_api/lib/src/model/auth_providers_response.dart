//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/auth_providers_response_providers.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_providers_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthProvidersResponse {
  /// Returns a new [AuthProvidersResponse] instance.
  AuthProvidersResponse({required this.providers});

  /// Configured external login providers in fixed order.
  @JsonKey(name: r'providers', required: true, includeIfNull: false)
  final List<AuthProvidersResponseProviders> providers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthProvidersResponse && other.providers == providers;

  @override
  int get hashCode => providers.hashCode;

  factory AuthProvidersResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthProvidersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthProvidersResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
