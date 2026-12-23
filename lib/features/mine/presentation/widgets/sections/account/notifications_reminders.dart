import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/notification/unread_count.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/utils/date_format.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/features/mine/presentation/widgets/shared/shared.dart';
import 'package:luminous/features/settings/presentation/providers/notification/notification.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MineNotificationsReminderSection extends ConsumerWidget {
  const MineNotificationsReminderSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final settingsAsync = ref.watch(notificationSettingsControllerProvider);
    final settings =
        settingsAsync.asData?.value ?? const NotificationSettingsState();
    final unreadCountAsync = session.canAccessProtectedData
        ? ref.watch(notificationUnreadCountProvider)
        : const AsyncData<int>(0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MineSectionTitle(title: l10n.mineNotificationReminderSectionTitle),
        SizedBox(height: context.titleContentGap),
        FTileGroup(
          key: const Key('mine-notifications-reminder-section'),
          divider: FItemDivider.full,
          children: [
            FTile(
              key: const Key('mine-notification-settings-tile'),
              prefix: Icon(
                SemanticIcons.notificationBellRing,
                color: SemanticColor.primary.solid(context),
                size: IconSizeTokens.lg,
              ),
              title: Text(l10n.mineReminderSectionTitle),
              subtitle: Text(
                _reminderSummary(l10n, settings),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              suffix: const Icon(SemanticIcons.actionNext),
              onPress: () => context.push(Routes.settingsNotifications),
            ),
            FTile(
              key: const Key('mine-dnd-settings-tile'),
              prefix: Icon(
                SemanticIcons.recordSleep,
                color: SemanticColor.info.solid(context),
                size: IconSizeTokens.lg,
              ),
              title: Text(l10n.settingsNotificationsDndTitle),
              subtitle: Text(
                _dndSummary(l10n, settings, Localizations.localeOf(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              suffix: const Icon(SemanticIcons.actionNext),
              onPress: () => context.push(Routes.settingsNotificationsDnd),
            ),
            FTile(
              key: const Key('mine-notification-inbox-tile'),
              prefix: Icon(
                SemanticIcons.actionMessage,
                color: SemanticColor.neutral.solid(context),
                size: IconSizeTokens.lg,
              ),
              title: Text(l10n.mineNotificationInboxTitle),
              subtitle: Text(
                _inboxSummary(l10n, session, unreadCountAsync),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              suffix: const Icon(SemanticIcons.actionNext),
              onPress: () =>
                  pushAuthRequiredRoute(context, Routes.notifications),
            ),
          ],
        ),
      ],
    );
  }

  String _reminderSummary(
    AppLocalizations l10n,
    NotificationSettingsState settings,
  ) {
    final enabledCount = _enabledReminderCount(settings);
    final enabledSummary = l10n.settingsNotificationsSummary(enabledCount);
    // The second segment is a different dimension (how far ahead reminders
    // fire), so it carries its own wording — the bare "Off" read as a
    // contradiction of the "enabled" count beside it.
    final advanceSummary = settings.reminderAdvanceMinutes <= 0
        ? l10n.settingsNotificationsAdvanceLeadOff
        : l10n.settingsNotificationsAdvanceLeadMinutes(
            settings.reminderAdvanceMinutes,
          );
    return '$enabledSummary · $advanceSummary';
  }

  int _enabledReminderCount(NotificationSettingsState settings) {
    var count = 0;
    if (settings.medicationReminders) count += 1;
    if (settings.waterReminders) count += 1;
    if (settings.isSleepReminderEnabled) count += 1;
    return count;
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

  String _inboxSummary(
    AppLocalizations l10n,
    AuthSessionState session,
    AsyncValue<int> unreadCountAsync,
  ) {
    if (!session.canAccessProtectedData) {
      return l10n.mineNotificationInboxSignedOutSummary;
    }
    return unreadCountAsync.maybeWhen(
      data: l10n.mineNotificationInboxUnreadSummary,
      orElse: () => l10n.mineNotificationInboxLoadingSummary,
    );
  }

  String _formatTimeOfDay(TimeOfDay? time, Locale locale) {
    if (time == null) return '—';
    return formatTimeOfDay(time, locale);
  }
}
