//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_push_delivery_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPushDeliveryListResponseItems {
  /// Returns a new [AdminPushDeliveryListResponseItems] instance.
  AdminPushDeliveryListResponseItems({
    required this.id,

    required this.batchId,

    required this.userId,

    required this.userEmail,

    required this.title,

    required this.notificationId,

    required this.status,

    required this.errorMessage,

    required this.attempts,

    required this.lastAttemptAt,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'batchId', required: true, includeIfNull: false)
  final String batchId;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'userEmail', required: true, includeIfNull: true)
  final String? userEmail;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'notificationId', required: true, includeIfNull: true)
  final String? notificationId;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminPushDeliveryListResponseItemsStatusEnum.unknownDefaultOpenApi,
  )
  final AdminPushDeliveryListResponseItemsStatusEnum status;

  @JsonKey(name: r'errorMessage', required: true, includeIfNull: true)
  final String? errorMessage;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  @JsonKey(name: r'lastAttemptAt', required: true, includeIfNull: false)
  final DateTime lastAttemptAt;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPushDeliveryListResponseItems &&
          other.id == id &&
          other.batchId == batchId &&
          other.userId == userId &&
          other.userEmail == userEmail &&
          other.title == title &&
          other.notificationId == notificationId &&
          other.status == status &&
          other.errorMessage == errorMessage &&
          other.attempts == attempts &&
          other.lastAttemptAt == lastAttemptAt &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      batchId.hashCode +
      userId.hashCode +
      (userEmail == null ? 0 : userEmail.hashCode) +
      title.hashCode +
      (notificationId == null ? 0 : notificationId.hashCode) +
      status.hashCode +
      (errorMessage == null ? 0 : errorMessage.hashCode) +
      attempts.hashCode +
      lastAttemptAt.hashCode +
      createdAt.hashCode;

  factory AdminPushDeliveryListResponseItems.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminPushDeliveryListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminPushDeliveryListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminPushDeliveryListResponseItemsStatusEnum {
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

  const AdminPushDeliveryListResponseItemsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
