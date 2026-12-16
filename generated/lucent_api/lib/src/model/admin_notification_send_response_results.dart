//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_notification_send_response_results.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminNotificationSendResponseResults {
  /// Returns a new [AdminNotificationSendResponseResults] instance.
  AdminNotificationSendResponseResults({
    required this.userId,

    required this.notificationId,

    required this.inApp,

    required this.push,

    required this.error,
  });

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'notificationId', required: true, includeIfNull: true)
  final String? notificationId;

  @JsonKey(
    name: r'inApp',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminNotificationSendResponseResultsInAppEnum.unknownDefaultOpenApi,
  )
  final AdminNotificationSendResponseResultsInAppEnum inApp;

  @JsonKey(
    name: r'push',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminNotificationSendResponseResultsPushEnum.unknownDefaultOpenApi,
  )
  final AdminNotificationSendResponseResultsPushEnum push;

  @JsonKey(name: r'error', required: true, includeIfNull: true)
  final String? error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminNotificationSendResponseResults &&
          other.userId == userId &&
          other.notificationId == notificationId &&
          other.inApp == inApp &&
          other.push == push &&
          other.error == error;

  @override
  int get hashCode =>
      userId.hashCode +
      (notificationId == null ? 0 : notificationId.hashCode) +
      inApp.hashCode +
      push.hashCode +
      (error == null ? 0 : error.hashCode);

  factory AdminNotificationSendResponseResults.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminNotificationSendResponseResultsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminNotificationSendResponseResultsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminNotificationSendResponseResultsInAppEnum {
  @JsonValue(r'created')
  created(r'created'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminNotificationSendResponseResultsInAppEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdminNotificationSendResponseResultsPushEnum {
  @JsonValue(r'skipped')
  skipped(r'skipped'),
  @JsonValue(r'sent')
  sent(r'sent'),
  @JsonValue(r'not_configured')
  notConfigured(r'not_configured'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminNotificationSendResponseResultsPushEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
