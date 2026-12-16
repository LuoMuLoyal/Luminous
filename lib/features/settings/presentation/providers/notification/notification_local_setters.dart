part of 'notification.dart';

/// 本地偏好 setter 分组:写入 SharedPreferences 的本地设置项。
///
/// 与远程同步相关的 setter 在 [NotificationRemoteSync] 中,本 mixin 只负责
/// 纯本地持久化的设置(药物提醒、睡眠提醒开关副本、声音/震动、提前时间)与
/// [reset]。免打扰与主动跟进已上云。与主文件共享同一 library scope,可直接
/// 访问私有常量与 [NotificationSettingsControllerCore._save]。
mixin NotificationLocalSetters on NotificationSettingsControllerCore {
  Future<void> setMedicationReminders(bool enabled) async {
    final next = (state.asData?.value ?? const NotificationSettingsState())
        .copyWith(medicationReminders: enabled);
    await _save(
      next,
      update: (preferences) => preferences.set(_medicationKey, enabled),
    );
  }

  Future<void> setSleepReminders(bool enabled) async {
    final next = (state.asData?.value ?? const NotificationSettingsState())
        .copyWith(sleepReminders: enabled);
    await _save(
      next,
      update: (preferences) => preferences.set(_sleepRemindersKey, enabled),
    );
  }

  Future<void> setNotificationSoundEnabled(bool enabled) async {
    final next = (state.asData?.value ?? const NotificationSettingsState())
        .copyWith(notificationSoundEnabled: enabled);
    await _save(
      next,
      update: (preferences) => preferences.set(_soundEnabledKey, enabled),
    );
  }

  Future<void> setNotificationVibrationEnabled(bool enabled) async {
    final next = (state.asData?.value ?? const NotificationSettingsState())
        .copyWith(notificationVibrationEnabled: enabled);
    await _save(
      next,
      update: (preferences) => preferences.set(_vibrationEnabledKey, enabled),
    );
  }

  Future<void> setReminderAdvanceMinutes(int minutes) async {
    final next = (state.asData?.value ?? const NotificationSettingsState())
        .copyWith(reminderAdvanceMinutes: minutes);
    await _save(
      next,
      update: (preferences) =>
          preferences.set(_reminderAdvanceMinutesKey, minutes),
    );
  }

  Future<void> reset() async {
    final auth = ref.read(authSessionProvider);
    if (auth.canAccessProtectedData && auth.userId != null) {
      await _saveRemotePreference(
        patch: const NotificationPreferencesPatch(
          isHealthAlertsEnabled: true,
          isWeeklyInsightEnabled: false,
          isWaterRemindersEnabled: true,
          isSleepReminderEnabled: false,
          isProactiveAssistantEnabled: false,
          isDndEnabled: false,
          clearSleepBedtime: true,
          clearSleepWakeTime: true,
          clearDndStart: true,
          clearDndEnd: true,
        ),
        update: (current) => current.copyWith(
          healthAlerts: true,
          weeklySummary: false,
          waterReminders: true,
          isSleepReminderEnabled: false,
          proactiveAssistantEnabled: false,
          dndEnabled: false,
          sleepBedtime: null,
          sleepWakeTime: null,
          dndStartTime: null,
          dndEndTime: null,
        ),
      );
    }
    await _save(
      NotificationSettingsState(
        permissionState:
            state.asData?.value.permissionState ??
            NotificationPermissionState.unsupported,
        // Explicitly null out the time fields so the list page renders
        // "未设置" after a reset, instead of inheriting the freezed
        // `@Default(TimeOfDay(...))` which would desync from the sub-page.
        sleepBedtime: null,
        sleepWakeTime: null,
        dndStartTime: null,
        dndEndTime: null,
      ),
      update: (preferences) async {
        for (final key in _resetKeys) {
          await preferences.remove(key);
        }
        final userId = ref.read(authSessionProvider).userId;
        if (userId != null) {
          final scoped = ScopedPreferences(preferences, userId);
          for (final key in _legacyRemoteKeys) {
            await scoped.remove(key);
          }
          await scoped.remove(
            PrefKeys.settingsNotificationsRemoteMigrationCompleted,
          );
        }
      },
    );
  }
}
