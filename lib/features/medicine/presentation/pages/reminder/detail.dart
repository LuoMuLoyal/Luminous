import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/errors/user_message.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/network/contract/error_mapper.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/control/divider.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/medicine/domain/entities/reminder/reminder.dart';
import 'package:luminous/features/medicine/domain/entities/reminder/sound.dart';
import 'package:luminous/features/medicine/presentation/controllers/reminder_calendar.dart';
import 'package:luminous/features/medicine/presentation/providers/data_access.dart';
import 'package:luminous/features/medicine/presentation/providers/reminder/reminders.dart';
import 'package:luminous/features/medicine/presentation/routes.dart';
import 'package:luminous/features/medicine/presentation/utils/reminder_format.dart';
import 'package:luminous/features/medicine/presentation/widgets/reminder/detail/delete_dialog.dart';
import 'package:luminous/features/medicine/presentation/widgets/reminder/detail/detail_info_tiles.dart';
import 'package:luminous/features/medicine/presentation/widgets/reminder/detail/loading.dart';
import 'package:luminous/features/medicine/presentation/widgets/reminder/detail/log_panels.dart';
import 'package:luminous/features/today/presentation/providers/user_timezone.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MedicineReminderDetailPage extends ConsumerWidget {
  const MedicineReminderDetailPage({
    super.key,
    required this.currentMedicineId,
  });

  final String currentMedicineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);

    final Widget content;

    if (!session.canAccessProtectedData) {
      final width = MediaQuery.sizeOf(context).width;
      content = ResponsiveContentFrame(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              session.isLoading
                  ? const ReminderLoading()
                  : AuthRequiredDialogGate(
                      onLogin: () => unawaited(
                        context.push(loginRouteForCurrentLocation(context)),
                      ),
                    ),
            ],
          ),
        ),
      );
    } else {
      final detail = ref.watch(
        medicineReminderDetailProvider(currentMedicineId),
      );

      final width = MediaQuery.sizeOf(context).width;
      content = ResponsiveContentFrame(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              detail.when(
                data: (data) => _ReminderDetailBody(data: data),
                loading: () => const ReminderLoading(),
                error: (error, _) {
                  // provider 抛的是 failure 通道的 LucentFailureException；
                  // 用 mapper 还原出 failure 再按 code 判定（不解析 message）。
                  final isNotFound =
                      LucentErrorMapper.fromObject(error).code ==
                      kMedicineReminderNotFoundCode;
                  return StateErrorView(
                    title: isNotFound
                        ? l10n.medicineReminderNotFoundTitle
                        : l10n.medicineReminderGenericErrorTitle,
                    description: isNotFound
                        ? l10n.medicineReminderNotFoundDescription
                        : l10n.medicineReminderGenericErrorDescription,
                    icon: SemanticIcons.statusError,
                    actionLabel: l10n.todayRetryAction,
                    onAction: () => ref.invalidate(
                      medicineReminderDetailProvider(currentMedicineId),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    final actions = <Widget>[
      if (session.canAccessProtectedData)
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => MedicineReminderEditRoute(
            medicineId: currentMedicineId,
          ).push(context),
          child: Text(l10n.recordEditAction),
        ),
    ];

    return PageScaffold(
      title: l10n.medicineReminderDetailTitle,
      actions: actions,
      child: SingleChildScrollView(child: content),
    );
  }
}

class _ReminderDetailBody extends ConsumerWidget {
  const _ReminderDetailBody({required this.data});

  final MedicineReminderDetailData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reminders = [...data.reminders]..sort(compareReminderTime);
    final isActive = reminders.any((item) => item.isActive);
    final soundPreference =
        ref.watch(medicineReminderSoundProvider).asData?.value ??
        MedicineReminderSoundPreference.defaultTone;
    final hasNote = data.reminders.any(
      (item) => (item.note ?? '').trim().isNotEmpty,
    );
    final canOpenDetail =
        data.medicine.sourceRefId != null &&
        (data.medicine.source == 'cn' || data.medicine.source == 'drugbank');
    final typography = context.theme.typography;

    final Widget medicineCard = FCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            // 状态徽标是固有宽度组件(FBadge.raw):放进 Row 会先占满固有宽度,
            // 把药名/剂量挤成多行;Wrap + spaceBetween 保持左信息右徽标,
            // 放不下时徽标换到下一行。
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: Spacing.md,
              runSpacing: Spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.medicine.displayName,
                      style: typography.body.md.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      medicineDoseText(l10n, data.medicine),
                      style: typography.body.xs.copyWith(
                        color: SemanticColor.neutral.solid(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                FBadge.raw(
                  builder: (context, style) {
                    final pillColor = isActive
                        ? SemanticColor.primary
                        : SemanticColor.neutral;
                    final foreground = pillColor.solid(context);
                    return DecoratedBox(
                      decoration: ShapeDecoration(
                        color: pillColor.muted(context),
                        shape: RoundedSuperellipseBorder(
                          borderRadius: context.theme.style.borderRadius.xs,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: Spacing.xs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isActive
                                  ? l10n.medicineReminderEnabledStatus
                                  : l10n.medicineReminderDisabledStatus,
                              style: context.theme.typography.body.xs.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const AppDivider(),
          // Active/inactive toggle — allows switching without entering edit page.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.lg,
              vertical: Spacing.md,
            ),
            child: Row(
              children: [
                Icon(
                  SemanticIcons.dosePower,
                  color: isActive
                      ? SemanticColor.primary.solid(context)
                      : SemanticColor.neutral.solid(context),
                  size: IconSizeTokens.sm,
                ),
                const SizedBox(width: Spacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.medicineReminderToggleActiveLabel,
                        style: typography.body.sm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        isActive
                            ? l10n.medicineReminderEnabledStatus
                            : l10n.medicineReminderDisabledStatus,
                        style: typography.body.sm.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ],
                  ),
                ),
                FSwitch(
                  value: isActive,
                  onChange: (value) => _toggleReminderActive(
                    ref,
                    context,
                    l10n,
                    reminders,
                    value,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Widget topCard = canOpenDetail
        ? FTappable(
            onPress: () => MedicineDetailRoute(
              source: data.medicine.source,
              id: data.medicine.sourceRefId!,
            ).push(context),
            child: medicineCard,
          )
        : medicineCard;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topCard,
          const SizedBox(height: Spacing.lg),
          ReminderDetailInfoTiles(
            l10n: l10n,
            data: data,
            reminders: reminders,
            soundPreference: soundPreference,
            hasNote: hasNote,
          ),
          const SizedBox(height: Spacing.lg),
          ReminderTodayLogPanel(logs: data.todayLogs),
          const SizedBox(height: Spacing.lg),
          ReminderDeliveryLogPanel(logs: data.deliveryLogs),
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: Spacing.lg),
            FButton(
              key: const Key('medicine-reminder-add-to-calendar-button'),
              variant: FButtonVariant.outline,
              onPress: () => _addToSystemCalendar(
                context,
                ref,
                l10n,
                reminders: reminders,
              ),
              prefix: const Icon(SemanticIcons.actionAddToCalendar),
              child: Text(l10n.medicineReminderAddToCalendarAction),
            ),
            const SizedBox(height: Spacing.lg),
            FButton(
              key: const Key('medicine-reminder-delete-button'),
              variant: FButtonVariant.destructive,
              onPress: () async {
                final confirmed = await showMedicineReminderDeleteDialog(
                  context,
                );
                if (confirmed != true) return;
                final deleted = await ref
                    .read(medicineReminderFormProvider.notifier)
                    .deleteGroup(reminders);
                if (deleted && context.mounted) {
                  unawaited(
                    Toast.show(context, l10n.medicineReminderDeletedToast),
                  );
                  context.pop();
                } else if (context.mounted) {
                  unawaited(
                    Toast.show(context, l10n.medicineReminderDeleteFailedToast),
                  );
                }
              },
              prefix: const Icon(SemanticIcons.actionDelete),
              child: Text(l10n.medicineReminderDeleteAction),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _addToSystemCalendar(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    required List<MedicineReminderItem> reminders,
  }) async {
    final timeZoneName = await readUserTimezone(ref);
    if (!context.mounted) return;

    final event = buildReminderCalendarEvent(
      reminders: reminders,
      title: _calendarEventTitle(reminders, l10n),
      description: reminders.first.note,
      timeZoneName: timeZoneName,
    );

    final failure = event.fold((failure) => failure, (event) => null);
    if (failure != null) {
      await Toast.show(context, userMessageFromError(failure, l10n: l10n));
      return;
    }

    final built = event.getRight().toNullable()!;
    bool saved;
    try {
      saved = await ref.read(reminderCalendarWriterProvider).addEvent(built);
    } catch (_) {
      if (!context.mounted) return;
      await Toast.show(context, l10n.medicineReminderCalendarFailed);
      return;
    }
    if (!context.mounted) return;

    // `false` covers user dismissal, denied permission, and no calendar app —
    // all refusals. Never report success for them.
    final writeFailure = calendarWriteFailure(saved);
    await Toast.show(
      context,
      writeFailure == null
          ? l10n.medicineReminderCalendarAddedToast
          : userMessageFromError(writeFailure, l10n: l10n),
    );
  }

  /// Titles the calendar entry with the medicine name so the user can tell
  /// entries apart in their calendar app.
  String _calendarEventTitle(
    List<MedicineReminderItem> reminders,
    AppLocalizations l10n,
  ) {
    final label = reminders.first.label?.trim();
    if (label != null && label.isNotEmpty) return label;
    return l10n.medicineReminderCalendarEventTitle;
  }

  Future<void> _toggleReminderActive(
    WidgetRef ref,
    BuildContext context,
    AppLocalizations l10n,
    List<MedicineReminderItem> reminders,
    bool newActive,
  ) async {
    if (reminders.isEmpty) return;
    final first = reminders.first;
    final input = MedicineReminderGroupWriteInput(
      currentMedicineId: first.currentMedicineId!,
      label: first.label,
      times: reminders
          .map(
            (r) => MedicineReminderTimeInput(
              hour: r.scheduledHour,
              minute: r.scheduledMinute,
            ),
          )
          .toList(),
      daysOfWeek: first.daysOfWeek,
      startDate: first.startDate,
      endDate: first.endDate,
      isActive: newActive,
      note: first.note,
    );
    final success = await ref
        .read(medicineReminderFormProvider.notifier)
        .saveGroup(existingReminders: reminders, input: input);
    if (context.mounted) {
      unawaited(
        Toast.show(
          context,
          success
              ? l10n.medicineReminderSavedToast
              : l10n.medicineReminderToggleFailedToast,
        ),
      );
    }
  }
}
