//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_push_retry_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPushRetryResponse {
  /// Returns a new [AdminPushRetryResponse] instance.
  AdminPushRetryResponse({
    required this.id,

    required this.status,

    required this.attempts,

    required this.errorMessage,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminPushRetryResponseStatusEnum.unknownDefaultOpenApi,
  )
  final AdminPushRetryResponseStatusEnum status;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  @JsonKey(name: r'errorMessage', required: true, includeIfNull: true)
  final String? errorMessage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPushRetryResponse &&
          other.id == id &&
          other.status == status &&
          other.attempts == attempts &&
          other.errorMessage == errorMessage;

  @override
  int get hashCode =>
      id.hashCode +
      status.hashCode +
      attempts.hashCode +
      (errorMessage == null ? 0 : errorMessage.hashCode);

  factory AdminPushRetryResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminPushRetryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPushRetryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminPushRetryResponseStatusEnum {
  @JsonValue(r'sent')
  sent(r'sent'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'not_configured')
  notConfigured(r'not_configured'),
  @JsonValue(r'skipped')
  skipped(r'skipped'),
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminPushRetryResponseStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
