//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_share_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminShareListResponseItems {
  /// Returns a new [AdminShareListResponseItems] instance.
  AdminShareListResponseItems({
    required this.id,

    required this.userId,

    required this.userEmail,

    required this.eventId,

    required this.expiresAt,

    required this.revokedAt,

    required this.accessCount,

    required this.createdAt,

    required this.status,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'userEmail', required: true, includeIfNull: true)
  final String? userEmail;

  @JsonKey(name: r'eventId', required: true, includeIfNull: true)
  final String? eventId;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  @JsonKey(name: r'revokedAt', required: true, includeIfNull: true)
  final String? revokedAt;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'accessCount', required: true, includeIfNull: false)
  final int accessCount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminShareListResponseItemsStatusEnum.unknownDefaultOpenApi,
  )
  final AdminShareListResponseItemsStatusEnum status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminShareListResponseItems &&
          other.id == id &&
          other.userId == userId &&
          other.userEmail == userEmail &&
          other.eventId == eventId &&
          other.expiresAt == expiresAt &&
          other.revokedAt == revokedAt &&
          other.accessCount == accessCount &&
          other.createdAt == createdAt &&
          other.status == status;

  @override
  int get hashCode =>
      id.hashCode +
      userId.hashCode +
      (userEmail == null ? 0 : userEmail.hashCode) +
      (eventId == null ? 0 : eventId.hashCode) +
      expiresAt.hashCode +
      (revokedAt == null ? 0 : revokedAt.hashCode) +
      accessCount.hashCode +
      createdAt.hashCode +
      status.hashCode;

  factory AdminShareListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$AdminShareListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminShareListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminShareListResponseItemsStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'revoked')
  revoked(r'revoked'),
  @JsonValue(r'expired')
  expired(r'expired'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminShareListResponseItemsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
