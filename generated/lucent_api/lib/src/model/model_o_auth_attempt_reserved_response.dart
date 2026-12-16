//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_o_auth_attempt_reserved_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelOAuthAttemptReservedResponse {
  /// Returns a new [ModelOAuthAttemptReservedResponse] instance.
  ModelOAuthAttemptReservedResponse({
    required this.attemptId,

    required this.status,

    required this.available,

    required this.reason,
  });

  @JsonKey(name: r'attemptId', required: true, includeIfNull: false)
  final String attemptId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  @JsonKey(name: r'available', required: true, includeIfNull: false)
  final bool available;

  @JsonKey(
    name: r'reason',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ModelOAuthAttemptReservedResponseReasonEnum.unknownDefaultOpenApi,
  )
  final ModelOAuthAttemptReservedResponseReasonEnum reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelOAuthAttemptReservedResponse &&
          other.attemptId == attemptId &&
          other.status == status &&
          other.available == available &&
          other.reason == reason;

  @override
  int get hashCode =>
      attemptId.hashCode +
      status.hashCode +
      available.hashCode +
      reason.hashCode;

  factory ModelOAuthAttemptReservedResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelOAuthAttemptReservedResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelOAuthAttemptReservedResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelOAuthAttemptReservedResponseReasonEnum {
  @JsonValue(r'oauth_not_supported')
  oauthNotSupported(r'oauth_not_supported'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelOAuthAttemptReservedResponseReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
