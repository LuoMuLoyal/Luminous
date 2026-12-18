//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_account.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseAccount {
  /// Returns a new [UserDataExportResponseAccount] instance.
  UserDataExportResponseAccount({
    required this.id,

    required this.email,

    required this.nickname,

    required this.avatar,

    required this.status,

    required this.emailVerifiedAt,

    required this.lastLoginAt,

    required this.createdAt,

    required this.updatedAt,
  });

  /// User id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Account email.
  @JsonKey(name: r'email', required: true, includeIfNull: true)
  final String? email;

  /// Display nickname.
  @JsonKey(name: r'nickname', required: true, includeIfNull: true)
  final String? nickname;

  /// Avatar URL.
  @JsonKey(name: r'avatar', required: true, includeIfNull: true)
  final String? avatar;

  /// Account status.
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  /// Email verification time.
  @JsonKey(name: r'emailVerifiedAt', required: true, includeIfNull: true)
  final String? emailVerifiedAt;

  /// Last login time.
  @JsonKey(name: r'lastLoginAt', required: true, includeIfNull: true)
  final String? lastLoginAt;

  /// Account creation time (ISO 8601).
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Last account update time (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseAccount &&
          other.id == id &&
          other.email == email &&
          other.nickname == nickname &&
          other.avatar == avatar &&
          other.status == status &&
          other.emailVerifiedAt == emailVerifiedAt &&
          other.lastLoginAt == lastLoginAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      (email == null ? 0 : email.hashCode) +
      (nickname == null ? 0 : nickname.hashCode) +
      (avatar == null ? 0 : avatar.hashCode) +
      status.hashCode +
      (emailVerifiedAt == null ? 0 : emailVerifiedAt.hashCode) +
      (lastLoginAt == null ? 0 : lastLoginAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory UserDataExportResponseAccount.fromJson(Map<String, dynamic> json) =>
      _$UserDataExportResponseAccountFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataExportResponseAccountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
