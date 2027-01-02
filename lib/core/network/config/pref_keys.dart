/// Centralized preference key registry.
///
/// All preference keys used across the app are defined here to:
///   - Prevent key collisions between features.
///   - Make it easy to audit what is persisted locally.
///   - Enable centralized key renaming/migration if needed.
///
/// Convention: `domain.subdomain.field` in dot notation.
abstract final class PrefKeys {
  // ── App ────────────────────────────────────────────────────────────────

  static const appLocale = 'app.locale';

  /// Whether the first-launch onboarding has been completed.
  static const onboardingCompleted = 'onboarding.completed';

  // ── Theme ──────────────────────────────────────────────────────────────

  static const themeMode = 'theme.mode';
  static const themeFamily = 'theme.family';

  // ── Accessibility ──────────────────────────────────────────────────────

  static const accessibilityFontSize = 'accessibility.fontSize';
  static const accessibilityReduceAnimations = 'accessibility.reduceAnimations';
  static const accessibilityHighContrast = 'accessibility.highContrast';

  // ── Developer Settings ─────────────────────────────────────────────────

  static const developerApiEndpoint = 'developer.apiEndpoint';
  static const developerCustomApiUrl = 'developer.customApiUrl';
  static const developerLogLevel = 'developer.logLevel';

  // ── Feature Flags ─────────────────────────────────────────────────────

  static const featureFlagsOnDeviceRuntime = 'featureFlags.onDeviceRuntime';
  static const featureFlagsRuntimeProvider = 'featureFlags.runtimeProvider';
  static const featureFlagsGenUiEnabled = 'featureFlags.genUiEnabled';
  static const featureFlagsAssistantStreamMode =
      'featureFlags.assistantStreamMode';
  static const featureFlagsMedicineBarcodeScan =
      'featureFlags.medicineBarcodeScan';
  static const featureFlagsReportExportPdf = 'featureFlags.reportExportPdf';

  // ── 端侧模型 ────────────────────────────────────────────────────────────

  /// 用户选中的端侧模型 id（`ModelSource.id`，形如 `owner/repo/file.gguf`）。
  ///
  /// 只存 id，不存解析后的描述符：摘要与大小每次运行都从 host 重新读，
  /// 存下来会把一个本该跟随实际文件的値冻结住。
  static const localModelId = 'localModel.id';

  // ── Plugins ────────────────────────────────────────────────────────────

  /// 当前选中的插件 profile id（`plugins/profiles/*.json`）。
  static const pluginProfileId = 'plugins.profile.id';

  /// 本地安装的外部插件记录列表（JSON 数组）。
  static const pluginExternals = 'plugins.external.installed';

  // ── Shell / Navigation ─────────────────────────────────────────────────

  /// 底部导航的用户配置（`NavConfig.toJson()`）。
  ///
  /// 键不存在 = 全部跟随注册表默认；存在即整份快照，不是补丁。
  static const shellNavConfig = 'shell.navConfig';

  // ── Medicine ───────────────────────────────────────────────────────────

  static const medicineReminderSound = 'medicine.reminder.sound';
  static const medicineReminderScheduledNotificationIds =
      'medicine.reminder.scheduledNotificationIds';
  static const medicineSearchRecentKeywords = 'medicine.search.recentKeywords';

  /// 关系图组件的显示变体前缀（`<prefix><componentId>` → `list` / `graph`）。
  ///
  /// 按组件 id 分别记住：用户可能想看「机制通路」的图，但「级联」保持列表。
  static const medicineGraphViewModePrefix = 'medicine.graph.viewMode.';

  // ── Record ─────────────────────────────────────────────────────────────

  static const recordQuickEntryDynamicSort =
      'record.quickEntry.dynamicSortEnabled';
  static const recordQuickEntryCustomOrder = 'record.quickEntry.customOrder';
  static const recordQuickEntryCollapsed = 'record.quickEntry.collapsed';
  static const recordQuickEntryWaterDefaultAmountMl =
      'record.quickEntry.water.defaultAmountMl';
  static const recordQuickEntryWaterCustomMl =
      'record.quickEntry.water.customMl';
  static const recordQuickEntryWaterBadgeMode =
      'record.quickEntry.water.badgeMode';
  static const recordQuickEntrySymptomDefaultSeverity =
      'record.quickEntry.symptom.defaultSeverity';
  static const recordQuickEntrySymptomEnabledChoices =
      'record.quickEntry.symptom.enabledChoices';
  static const recordQuickEntryMoodBadgeMode =
      'record.quickEntry.mood.badgeMode';
  static const recordQuickEntryMedicationAutoRecordSingle =
      'record.quickEntry.medication.autoRecordSingle';
  static const recordQuickEntryMedicationShowAlreadyRecordedHint =
      'record.quickEntry.medication.showAlreadyRecordedHint';
  static const recordQuickEntryCustomIcons = 'record.quickEntry.customIcons';

  /// Prefix for frequency-count keys: `record.quickEntry.freq.<type>`.
  static const recordQuickEntryFrequencyPrefix = 'record.quickEntry.freq.';

  // ── Settings / Notifications ──────────────────────────────────────────

  static const settingsNotificationsMedicationReminders =
      'settings.notifications.medicationReminders';
  static const settingsNotificationsHealthAlerts =
      'settings.notifications.healthAlerts';
  static const settingsNotificationsWeeklySummary =
      'settings.notifications.weeklySummary';
  static const settingsNotificationsWaterReminders =
      'settings.notifications.waterReminders';
  static const settingsNotificationsSleepReminders =
      'settings.notifications.sleepReminders';
  static const settingsNotificationsSleepReminderEnabled =
      'settings.notifications.isSleepReminderEnabled';
  static const settingsNotificationsSleepBedtime =
      'settings.notifications.sleepBedtime';
  static const settingsNotificationsSleepWakeTime =
      'settings.notifications.sleepWakeTime';
  static const settingsNotificationsRemoteMigrationCompleted =
      'settings.notifications.remoteMigrationCompleted';
  static const settingsNotificationsLegacyMigrationOwner =
      'settings.notifications.legacyMigrationOwner';
  static const settingsNotificationsSleepScheduledNotificationIds =
      'settings.notifications.sleepScheduledNotificationIds';
  static const settingsNotificationsProactiveAssistant =
      'settings.notifications.proactiveAssistant';
  static const settingsNotificationsDndEnabled =
      'settings.notifications.dnd.enabled';
  static const settingsNotificationsDndStartTime =
      'settings.notifications.dnd.startTime';
  static const settingsNotificationsDndEndTime =
      'settings.notifications.dnd.endTime';
  static const settingsNotificationsSoundEnabled =
      'settings.notifications.soundEnabled';
  static const settingsNotificationsVibrationEnabled =
      'settings.notifications.vibrationEnabled';
  static const settingsNotificationsReminderAdvanceMinutes =
      'settings.notifications.reminderAdvanceMinutes';

  /// Returns the account-scoped form of a notification preference key.
  ///
  /// The unscoped constants above are retained as the legacy keys used by
  /// older installations during the first-account migration only.
  static String settingsNotificationsScoped(String key, String userId) =>
      '$key.user.$userId';

  // ── Settings / Data Storage ───────────────────────────────────────────

  static const settingsDataStorageRetentionPeriod =
      'settings.dataStorage.retentionPeriod';
  static const settingsDataStorageImageQuality =
      'settings.dataStorage.imageQuality';
  static const settingsDataStorageSyncPreference =
      'settings.dataStorage.syncPreference';

  // ── Health Data ───────────────────────────────────────────────────────

  static const healthAutoSyncEnabled = 'health.autoSync.enabled';
}
