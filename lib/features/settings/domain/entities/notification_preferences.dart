import 'package:meta/meta.dart';

@immutable
class NotificationPreferences {
  const NotificationPreferences({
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

  const NotificationPreferences.defaults({required this.configured})
    : isHealthAlertsEnabled = true,
      isWeeklyInsightEnabled = false,
      isWaterRemindersEnabled = true,
      isSleepReminderEnabled = false,
      sleepBedtimeMinutes = null,
      sleepWakeTimeMinutes = null,
      isProactiveAssistantEnabled = false,
      isDndEnabled = false,
      dndStartMinutes = null,
      dndEndMinutes = null,
      updatedAt = null;

  final bool isHealthAlertsEnabled;
  final bool isWeeklyInsightEnabled;
  final bool isWaterRemindersEnabled;
  final bool isSleepReminderEnabled;
  final int? sleepBedtimeMinutes;
  final int? sleepWakeTimeMinutes;
  final bool isProactiveAssistantEnabled;
  final bool isDndEnabled;
  final int? dndStartMinutes;
  final int? dndEndMinutes;
  final bool configured;
  final String? updatedAt;

  NotificationPreferences copyWith({
    bool? isHealthAlertsEnabled,
    bool? isWeeklyInsightEnabled,
    bool? isWaterRemindersEnabled,
    bool? isSleepReminderEnabled,
    Object? sleepBedtimeMinutes = _keep,
    Object? sleepWakeTimeMinutes = _keep,
    bool? isProactiveAssistantEnabled,
    bool? isDndEnabled,
    Object? dndStartMinutes = _keep,
    Object? dndEndMinutes = _keep,
    bool? configured,
    Object? updatedAt = _keep,
  }) {
    return NotificationPreferences(
      isHealthAlertsEnabled:
          isHealthAlertsEnabled ?? this.isHealthAlertsEnabled,
      isWeeklyInsightEnabled:
          isWeeklyInsightEnabled ?? this.isWeeklyInsightEnabled,
      isWaterRemindersEnabled:
          isWaterRemindersEnabled ?? this.isWaterRemindersEnabled,
      isSleepReminderEnabled:
          isSleepReminderEnabled ?? this.isSleepReminderEnabled,
      sleepBedtimeMinutes: identical(sleepBedtimeMinutes, _keep)
          ? this.sleepBedtimeMinutes
          : sleepBedtimeMinutes as int?,
      sleepWakeTimeMinutes: identical(sleepWakeTimeMinutes, _keep)
          ? this.sleepWakeTimeMinutes
          : sleepWakeTimeMinutes as int?,
      isProactiveAssistantEnabled:
          isProactiveAssistantEnabled ?? this.isProactiveAssistantEnabled,
      isDndEnabled: isDndEnabled ?? this.isDndEnabled,
      dndStartMinutes: identical(dndStartMinutes, _keep)
          ? this.dndStartMinutes
          : dndStartMinutes as int?,
      dndEndMinutes: identical(dndEndMinutes, _keep)
          ? this.dndEndMinutes
          : dndEndMinutes as int?,
      configured: configured ?? this.configured,
      updatedAt: identical(updatedAt, _keep)
          ? this.updatedAt
          : updatedAt as String?,
    );
  }

  NotificationPreferences apply(NotificationPreferencesPatch patch) {
    return copyWith(
      isHealthAlertsEnabled: patch.isHealthAlertsEnabled,
      isWeeklyInsightEnabled: patch.isWeeklyInsightEnabled,
      isWaterRemindersEnabled: patch.isWaterRemindersEnabled,
      isSleepReminderEnabled: patch.isSleepReminderEnabled,
      sleepBedtimeMinutes: patch.clearSleepBedtime
          ? null
          : patch.sleepBedtimeMinutes ?? sleepBedtimeMinutes,
      sleepWakeTimeMinutes: patch.clearSleepWakeTime
          ? null
          : patch.sleepWakeTimeMinutes ?? sleepWakeTimeMinutes,
      isProactiveAssistantEnabled: patch.isProactiveAssistantEnabled,
      isDndEnabled: patch.isDndEnabled,
      dndStartMinutes: patch.clearDndStart
          ? null
          : patch.dndStartMinutes ?? dndStartMinutes,
      dndEndMinutes: patch.clearDndEnd
          ? null
          : patch.dndEndMinutes ?? dndEndMinutes,
    );
  }

  static const _keep = Object();
}

@immutable
class NotificationPreferencesPatch {
  const NotificationPreferencesPatch({
    this.isHealthAlertsEnabled,
    this.isWeeklyInsightEnabled,
    this.isWaterRemindersEnabled,
    this.isSleepReminderEnabled,
    this.sleepBedtimeMinutes,
    this.sleepWakeTimeMinutes,
    this.isProactiveAssistantEnabled,
    this.isDndEnabled,
    this.dndStartMinutes,
    this.dndEndMinutes,
    this.clearSleepBedtime = false,
    this.clearSleepWakeTime = false,
    this.clearDndStart = false,
    this.clearDndEnd = false,
  });

  final bool? isHealthAlertsEnabled;
  final bool? isWeeklyInsightEnabled;
  final bool? isWaterRemindersEnabled;
  final bool? isSleepReminderEnabled;
  final int? sleepBedtimeMinutes;
  final int? sleepWakeTimeMinutes;
  final bool? isProactiveAssistantEnabled;
  final bool? isDndEnabled;
  final int? dndStartMinutes;
  final int? dndEndMinutes;
  final bool clearSleepBedtime;
  final bool clearSleepWakeTime;
  final bool clearDndStart;
  final bool clearDndEnd;

  Map<String, Object?> toJson() {
    final json = <String, Object?>{};
    if (isHealthAlertsEnabled != null) {
      json['isHealthAlertsEnabled'] = isHealthAlertsEnabled;
    }
    if (isWeeklyInsightEnabled != null) {
      json['isWeeklyInsightEnabled'] = isWeeklyInsightEnabled;
    }
    if (isWaterRemindersEnabled != null) {
      json['isWaterRemindersEnabled'] = isWaterRemindersEnabled;
    }
    if (isSleepReminderEnabled != null) {
      json['isSleepReminderEnabled'] = isSleepReminderEnabled;
    }
    if (clearSleepBedtime || sleepBedtimeMinutes != null) {
      json['sleepBedtimeMinutes'] = clearSleepBedtime
          ? null
          : sleepBedtimeMinutes;
    }
    if (clearSleepWakeTime || sleepWakeTimeMinutes != null) {
      json['sleepWakeTimeMinutes'] = clearSleepWakeTime
          ? null
          : sleepWakeTimeMinutes;
    }
    if (isProactiveAssistantEnabled != null) {
      json['isProactiveAssistantEnabled'] = isProactiveAssistantEnabled;
    }
    if (isDndEnabled != null) {
      json['isDndEnabled'] = isDndEnabled;
    }
    if (clearDndStart || dndStartMinutes != null) {
      json['dndStartMinutes'] = clearDndStart ? null : dndStartMinutes;
    }
    if (clearDndEnd || dndEndMinutes != null) {
      json['dndEndMinutes'] = clearDndEnd ? null : dndEndMinutes;
    }
    return json;
  }
}
