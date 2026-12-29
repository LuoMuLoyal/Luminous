//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_o_auth_authorize_url_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateOAuthAuthorizeUrlRequest {
  /// Returns a new [CreateOAuthAuthorizeUrlRequest] instance.
  CreateOAuthAuthorizeUrlRequest({this.callbackUri});

  /// 授权完成后的客户端回跳地址。支持 loopback、可信 CORS origin 下的 /login/oauth/{provider} 与 OAUTH_CALLBACK_SCHEMES 自定义 scheme。
  @JsonKey(name: r'callbackUri', required: false, includeIfNull: false)
  final String? callbackUri;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateOAuthAuthorizeUrlRequest &&
          other.callbackUri == callbackUri;

  @override
  int get hashCode => callbackUri.hashCode;

  factory CreateOAuthAuthorizeUrlRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateOAuthAuthorizeUrlRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateOAuthAuthorizeUrlRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
