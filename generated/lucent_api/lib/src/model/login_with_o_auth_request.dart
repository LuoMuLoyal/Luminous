//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_with_o_auth_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoginWithOAuthRequest {
  /// Returns a new [LoginWithOAuthRequest] instance.
  LoginWithOAuthRequest({required this.code, required this.state});

  /// OIDC 授权码
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  /// 授权时生成的 state
  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final String state;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginWithOAuthRequest &&
          other.code == code &&
          other.state == state;

  @override
  int get hashCode => code.hashCode + state.hashCode;

  factory LoginWithOAuthRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginWithOAuthRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoginWithOAuthRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
