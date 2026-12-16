//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_o_auth_unavailable_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelOAuthUnavailableResponse {
  /// Returns a new [ModelOAuthUnavailableResponse] instance.
  ModelOAuthUnavailableResponse({
    required this.available,

    required this.reason,

    required this.connectionId,
  });

  @JsonKey(name: r'available', required: true, includeIfNull: false)
  final bool available;

  @JsonKey(
    name: r'reason',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ModelOAuthUnavailableResponseReasonEnum.unknownDefaultOpenApi,
  )
  final ModelOAuthUnavailableResponseReasonEnum reason;

  @JsonKey(name: r'connectionId', required: true, includeIfNull: false)
  final String connectionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelOAuthUnavailableResponse &&
          other.available == available &&
          other.reason == reason &&
          other.connectionId == connectionId;

  @override
  int get hashCode =>
      available.hashCode + reason.hashCode + connectionId.hashCode;

  factory ModelOAuthUnavailableResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelOAuthUnavailableResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelOAuthUnavailableResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelOAuthUnavailableResponseReasonEnum {
  @JsonValue(r'oauth_not_supported')
  oauthNotSupported(r'oauth_not_supported'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelOAuthUnavailableResponseReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
