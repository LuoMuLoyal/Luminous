//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/user_data_export_response_account.dart';
import 'package:lucent_api/src/model/user_data_export_response_reminders.dart';
import 'package:lucent_api/src/model/user_data_export_response_settings.dart';
import 'package:lucent_api/src/model/user_data_export_response_dose_logs.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_events.dart';
import 'package:lucent_api/src/model/user_data_export_response_daily_records.dart';
import 'package:lucent_api/src/model/user_data_export_response_health_context.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponse {
  /// Returns a new [UserDataExportResponse] instance.
  UserDataExportResponse({
    required this.schemaVersion,

    required this.exportedAt,

    required this.account,

    required this.healthContext,

    required this.dailyRecords,

    required this.reminders,

    required this.doseLogs,

    required this.healthEvents,

    required this.settings,
  });

  /// Version of this portability document shape; currently 1.
  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'schemaVersion', required: true, includeIfNull: false)
  final int schemaVersion;

  /// Generation time (ISO 8601).
  @JsonKey(name: r'exportedAt', required: true, includeIfNull: false)
  final String exportedAt;

  @JsonKey(name: r'account', required: true, includeIfNull: false)
  final UserDataExportResponseAccount account;

  @JsonKey(name: r'healthContext', required: true, includeIfNull: false)
  final UserDataExportResponseHealthContext healthContext;

  /// All non-deleted daily records.
  @JsonKey(name: r'dailyRecords', required: true, includeIfNull: false)
  final List<UserDataExportResponseDailyRecords> dailyRecords;

  /// All non-deleted medicine reminders.
  @JsonKey(name: r'reminders', required: true, includeIfNull: false)
  final List<UserDataExportResponseReminders> reminders;

  /// All non-deleted medication dose logs.
  @JsonKey(name: r'doseLogs', required: true, includeIfNull: false)
  final List<UserDataExportResponseDoseLogs> doseLogs;

  /// All non-deleted health events with check-ins.
  @JsonKey(name: r'healthEvents', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthEvents> healthEvents;

  @JsonKey(name: r'settings', required: true, includeIfNull: false)
  final UserDataExportResponseSettings settings;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponse &&
          other.schemaVersion == schemaVersion &&
          other.exportedAt == exportedAt &&
          other.account == account &&
          other.healthContext == healthContext &&
          other.dailyRecords == dailyRecords &&
          other.reminders == reminders &&
          other.doseLogs == doseLogs &&
          other.healthEvents == healthEvents &&
          other.settings == settings;

  @override
  int get hashCode =>
      schemaVersion.hashCode +
      exportedAt.hashCode +
      account.hashCode +
      healthContext.hashCode +
      dailyRecords.hashCode +
      reminders.hashCode +
      doseLogs.hashCode +
      healthEvents.hashCode +
      settings.hashCode;

  factory UserDataExportResponse.fromJson(Map<String, dynamic> json) =>
      _$UserDataExportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataExportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
