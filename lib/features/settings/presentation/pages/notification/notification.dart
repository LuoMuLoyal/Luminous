import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/utils/date_format.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/core/widgets/common/control/settings/selected.dart';
import 'package:luminous/core/widgets/common/control/settings/tile_group.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/settings/domain/entities/notification_permission_state.dart';
import 'package:luminous/features/settings/presentation/providers/notification/notification.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settingsAsync = ref.watch(notificationSettingsControllerProvider);
    final settings =
        settingsAsync.asData?.value ?? const NotificationSettingsState();
    final controller = ref.read(
      notificationSettingsControllerProvider.notifier,
    );

    final width = MediaQuery.sizeOf(context).width;
    final content = ResponsiveContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (settings.permissionState !=
                NotificationPermissionState.unsupported)
              _PermissionCard(
                key: const Key('notification-permission-card'),
                state: settings.permissionState,
                onTap: () async {
                  if (settings.permissionState ==
                      NotificationPermissionState.granted) {
                    return;
                  }
                  if (settings.permissionState ==
                      NotificationPermissionState.permanentlyDenied) {
                    await controller.openSystemSettings();
                    return;
                  }
                  await controller.requestPermission();
                },
              ),
            const SizedBox(height: Spacing.xl),
            SectionLabel(label: l10n.settingsNotificationsGeneralGroup),
            SizedBox(height: context.titleContentGap),
            FTileGroup(
              style: settingsTileGroup(context.theme),
              children: [
                FTile(
                  key: const Key('notification-switch-health-alerts'),
                  title: Text(l10n.settingsNotificationsHealthAlerts),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setHealthAlerts(!settings.healthAlerts)
                      : null,
                  suffix: FSwitch(
                    value: settings.healthAlerts,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) => controller.setHealthAlerts(value),
                  ),
                ),
                FTile(
                  key: const Key('notification-switch-weekly-summary'),
                  title: Text(l10n.settingsNotificationsWeeklySummary),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () =>
                            controller.setWeeklySummary(!settings.weeklySummary)
                      : null,
                  suffix: FSwitch(
                    value: settings.weeklySummary,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) => controller.setWeeklySummary(value),
                  ),
                ),
                FTile(
                  key: const Key('notification-switch-proactive-assistant'),
                  title: Text(l10n.settingsNotificationsProactiveAssistant),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setProactiveAssistantEnabled(
                          !settings.proactiveAssistantEnabled,
                        )
                      : null,
                  suffix: FSwitch(
                    value: settings.proactiveAssistantEnabled,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) =>
                              controller.setProactiveAssistantEnabled(value),
                  ),
                ),
                FTile(
                  key: const Key('notification-switch-sound'),
                  title: Text(l10n.settingsNotificationsSound),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setNotificationSoundEnabled(
                          !settings.notificationSoundEnabled,
                        )
                      : null,
                  suffix: FSwitch(
                    value: settings.notificationSoundEnabled,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) =>
                              controller.setNotificationSoundEnabled(value),
                  ),
                ),
                FTile(
                  key: const Key('notification-switch-vibration'),
                  title: Text(l10n.settingsNotificationsVibration),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setNotificationVibrationEnabled(
                          !settings.notificationVibrationEnabled,
                        )
                      : null,
                  suffix: FSwitch(
                    value: settings.notificationVibrationEnabled,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) =>
                              controller.setNotificationVibrationEnabled(value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.xl),
            SectionLabel(label: l10n.settingsNotificationsReminderGroup),
            const SizedBox(height: Spacing.md),
            FTileGroup(
              style: settingsTileGroup(context.theme),
              children: [
                FTile(
                  key: const Key('notification-switch-medication'),
                  title: Text(l10n.settingsNotificationsMedicationReminders),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setMedicationReminders(
                          !settings.medicationReminders,
                        )
                      : null,
                  suffix: FSwitch(
                    value: settings.medicationReminders,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) => controller.setMedicationReminders(value),
                  ),
                ),
                FTile(
                  key: const Key('notification-switch-water'),
                  title: Text(l10n.mineReminderWaterTitle),
                  enabled: !settingsAsync.isLoading,
                  onPress: !settingsAsync.isLoading
                      ? () => controller.setWaterReminders(
                          !settings.waterReminders,
                        )
                      : null,
                  suffix: FSwitch(
                    value: settings.waterReminders,
                    enabled: !settingsAsync.isLoading,
                    onChange: settingsAsync.isLoading
                        ? null
                        : (value) => controller.setWaterReminders(value),
                  ),
                ),
                FTile(
                  title: Text(l10n.settingsNotificationsSleepReminderTitle),
                  details: Text(
                    _sleepReminderSummary(
                      l10n,
                      settings,
                      Localizations.localeOf(context),
                    ),
                  ),
                  suffix: const Icon(SemanticIcons.actionNext),
                  onPress: () =>
                      context.push(Routes.settingsNotificationsSleep),
                ),
                FTile(
                  title: Text(l10n.settingsNotificationsDndTitle),
                  details: Text(
                    _dndSummary(
                      l10n,
                      settings,
                      Localizations.localeOf(context),
                    ),
                  ),
                  suffix: const Icon(SemanticIcons.actionNext),
                  onPress: () => context.push(Routes.settingsNotificationsDnd),
                ),
                FTile(
                  title: Text(l10n.settingsNotificationsAdvance),
                  details: Text(_advanceSummary(l10n, settings)),
                  suffix: const Icon(SemanticIcons.actionNext),
                  onPress: () =>
                      _showAdvancePicker(context, settings, controller),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return PageScaffold(
      title: l10n.mineSettingsNotificationsTitle,
      child: SingleChildScrollView(child: content),
    );
  }
}

String _sleepReminderSummary(
  AppLocalizations l10n,
  NotificationSettingsState settings,
  Locale locale,
) {
  if (!settings.isSleepReminderEnabled) {
    return l10n.settingsNotificationsTimeUnset;
  }
  final bedtime = _formatTimeOfDay(settings.sleepBedtime, locale);
  final wakeTime = _formatTimeOfDay(settings.sleepWakeTime, locale);
  return '$bedtime - $wakeTime';
}

String _dndSummary(
  AppLocalizations l10n,
  NotificationSettingsState settings,
  Locale locale,
) {
  if (!settings.dndEnabled) {
    return l10n.settingsNotificationsTimeUnset;
  }
  final start = _formatTimeOfDay(settings.dndStartTime, locale);
  final end = _formatTimeOfDay(settings.dndEndTime, locale);
  return '$start - $end';
}

String _advanceSummary(
  AppLocalizations l10n,
  NotificationSettingsState settings,
) {
  if (settings.reminderAdvanceMinutes <= 0) {
    return l10n.settingsNotificationsAdvanceOff;
  }
  return l10n.settingsNotificationsAdvanceMinutes(
    settings.reminderAdvanceMinutes,
  );
}

Future<void> _showAdvancePicker(
  BuildContext context,
  NotificationSettingsState settings,
  NotificationSettingsController controller,
) async {
  final l10n = context.l10n;
  const options = <int>[0, 5, 10, 15, 30];

  await showFSheet(
    context: context,
    side: FLayout.btt,
    builder: (context) => _AdvancePickerSheet(
      options: options,
      selected: settings.reminderAdvanceMinutes,
      l10n: l10n,
      onSelect: (minutes) {
        unawaited(controller.setReminderAdvanceMinutes(minutes));
        Navigator.of(context).pop();
      },
    ),
  );
}

String _formatTimeOfDay(TimeOfDay? time, Locale locale) {
  if (time == null) return '—';
  return formatTimeOfDay(time, locale);
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({super.key, required this.state, required this.onTap});

  final NotificationPermissionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, subtitle, icon, color, ctaLabel) = switch (state) {
      NotificationPermissionState.granted => (
        l10n.settingsNotificationsPermissionEnabled,
        l10n.settingsNotificationsPermissionEnabledHint,
        SemanticIcons.statusDone,
        SemanticColor.primary.solid(context),
        null,
      ),
      NotificationPermissionState.denied => (
        l10n.settingsNotificationsPermissionDisabled,
        l10n.settingsNotificationsPermissionDisabledHint,
        SemanticIcons.statusError,
        SemanticColor.neutral.solid(context),
        null,
      ),
      NotificationPermissionState.permanentlyDenied => (
        l10n.settingsNotificationsPermissionPermanentlyDenied,
        l10n.settingsNotificationsPermissionPermanentlyDeniedHint,
        SemanticIcons.statusError,
        SemanticColor.destructive.solid(context),
        l10n.settingsNotificationsPermissionOpenSettings,
      ),
      NotificationPermissionState.unsupported => (
        l10n.settingsNotificationsPermissionUnsupported,
        '',
        SemanticIcons.statusError,
        SemanticColor.neutral.solid(context),
        null,
      ),
    };
    final typography = context.theme.typography;

    return FTileGroup(
      physics: const NeverScrollableScrollPhysics(),
      divider: FItemDivider.full,
      children: [
        // `FTile` truncates its own title/subtitle by design, which cut this
        // permission hint off mid-sentence — and it is the only explanation
        // of how to grant notifications. `FTile.raw` is Forui's documented
        // escape hatch for content that must lay out at full height.
        FTile.raw(
          key: key,
          onPress: state == NotificationPermissionState.granted ? null : onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: typography.body.sm.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: Spacing.xs),
                      Text(
                        subtitle,
                        style: typography.body.xs.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (state != NotificationPermissionState.granted) ...[
                const SizedBox(width: Spacing.sm),
                if (ctaLabel != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ctaLabel,
                        style: typography.body.xs.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      const Icon(SemanticIcons.actionNext),
                    ],
                  )
                else
                  const Icon(SemanticIcons.actionNext),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AdvancePickerSheet extends StatelessWidget {
  const _AdvancePickerSheet({
    required this.options,
    required this.selected,
    required this.l10n,
    required this.onSelect,
  });

  final List<int> options;
  final int selected;
  final AppLocalizations l10n;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.md),
              child: Text(
                l10n.settingsNotificationsAdvance,
                style: context.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FTileGroup(
              style: settingsTileGroup(context.theme),
              children: [
                for (final minutes in options)
                  FTile(
                    title: Text(
                      minutes == 0
                          ? l10n.settingsNotificationsAdvanceOff
                          : l10n.settingsNotificationsAdvanceMinutes(minutes),
                    ),
                    suffix: SelectedMark(isSelected: selected == minutes),
                    onPress: () => onSelect(minutes),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    return SheetSurface(child: body);
  }
}
