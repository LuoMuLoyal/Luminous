//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_settings_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationSettingsResponse {
  /// Returns a new [NotificationSettingsResponse] instance.
  NotificationSettingsResponse({
    required this.isHealthAlertsEnabled,

    required this.isWeeklyInsightEnabled,

    required this.isWaterRemindersEnabled,

    required this.isSleepReminderEnabled,

    required this.sleepBedtimeMinutes,

    required this.sleepWakeTimeMinutes,

    required this.isProactiveAssistantEnabled,

    required this.isDndEnabled,

    required this.dndStartMinutes,

    required this.dndEndMinutes,

    required this.configured,

    required this.updatedAt,
  });

  @JsonKey(name: r'isHealthAlertsEnabled', required: true, includeIfNull: false)
  final bool isHealthAlertsEnabled;

  @JsonKey(
    name: r'isWeeklyInsightEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool isWeeklyInsightEnabled;

  @JsonKey(
    name: r'isWaterRemindersEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool isWaterRemindersEnabled;

  @JsonKey(
    name: r'isSleepReminderEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool isSleepReminderEnabled;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'sleepBedtimeMinutes', required: true, includeIfNull: true)
  final int? sleepBedtimeMinutes;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'sleepWakeTimeMinutes', required: true, includeIfNull: true)
  final int? sleepWakeTimeMinutes;

  @JsonKey(
    name: r'isProactiveAssistantEnabled',
    required: true,
    includeIfNull: false,
  )
  final bool isProactiveAssistantEnabled;

  @JsonKey(name: r'isDndEnabled', required: true, includeIfNull: false)
  final bool isDndEnabled;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'dndStartMinutes', required: true, includeIfNull: true)
  final int? dndStartMinutes;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'dndEndMinutes', required: true, includeIfNull: true)
  final int? dndEndMinutes;

  /// Whether the user has a persisted preference row.
  @JsonKey(name: r'configured', required: true, includeIfNull: false)
  final bool configured;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: true)
  final String? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationSettingsResponse &&
          other.isHealthAlertsEnabled == isHealthAlertsEnabled &&
          other.isWeeklyInsightEnabled == isWeeklyInsightEnabled &&
          other.isWaterRemindersEnabled == isWaterRemindersEnabled &&
          other.isSleepReminderEnabled == isSleepReminderEnabled &&
          other.sleepBedtimeMinutes == sleepBedtimeMinutes &&
          other.sleepWakeTimeMinutes == sleepWakeTimeMinutes &&
          other.isProactiveAssistantEnabled == isProactiveAssistantEnabled &&
          other.isDndEnabled == isDndEnabled &&
          other.dndStartMinutes == dndStartMinutes &&
          other.dndEndMinutes == dndEndMinutes &&
          other.configured == configured &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      isHealthAlertsEnabled.hashCode +
      isWeeklyInsightEnabled.hashCode +
      isWaterRemindersEnabled.hashCode +
      isSleepReminderEnabled.hashCode +
      (sleepBedtimeMinutes == null ? 0 : sleepBedtimeMinutes.hashCode) +
      (sleepWakeTimeMinutes == null ? 0 : sleepWakeTimeMinutes.hashCode) +
      isProactiveAssistantEnabled.hashCode +
      isDndEnabled.hashCode +
      (dndStartMinutes == null ? 0 : dndStartMinutes.hashCode) +
      (dndEndMinutes == null ? 0 : dndEndMinutes.hashCode) +
      configured.hashCode +
      (updatedAt == null ? 0 : updatedAt.hashCode);

  factory NotificationSettingsResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
