import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/instrumentation/instrumentation.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/medicine/domain/services/reminder_notification_payload.dart';
import 'package:luminous/features/medicine/presentation/providers/data_access.dart';
import 'package:luminous/features/medicine/presentation/providers/workspace.dart';
import 'package:luminous/features/medicine/presentation/widgets/shared/workspace_parts.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Dose confirmation surface reached by tapping a medicine reminder
/// notification (or deep-linking to the same dose).
///
/// Presents the single dose that fired and lets the user confirm taken /
/// skipped / snoozed in one tap. It writes through the same
/// `DoseLogRepository.mark` path as the medicine tab and cancels the tapped
/// notification so the dose is not surfaced twice.
class MedicineDoseConfirmPage extends ConsumerStatefulWidget {
  const MedicineDoseConfirmPage({
    super.key,
    required this.reminderId,
    required this.date,
    required this.time,
    this.currentMedicineId,
    this.notificationId,
  });

  final String reminderId;
  final String date;
  final String time;
  final String? currentMedicineId;
  final int? notificationId;

  @override
  ConsumerState<MedicineDoseConfirmPage> createState() =>
      _MedicineDoseConfirmPageState();
}

class _MedicineDoseConfirmPageState
    extends ConsumerState<MedicineDoseConfirmPage> {
  bool _submitting = false;

  String? _resolveMedicineId() {
    final provided = widget.currentMedicineId?.trim();
    if (provided != null && provided.isNotEmpty) return provided;
    // Legacy notification payloads had no medicine id; resolve it from the
    // cached medicine workspace by matching the reminder slot.
    final workspace = ref.watch(medicineWorkspaceProvider).asData?.value;
    if (workspace == null) return null;
    for (final item in workspace.plan.items) {
      final medicineId = item.currentMedicineId;
      if (medicineId != null &&
          item.slots.any((slot) => slot.reminderId == widget.reminderId)) {
        return medicineId;
      }
    }
    return null;
  }

  CurrentMedicineItem? _resolveMedicine(String? medicineId) {
    if (medicineId == null) return null;
    final snapshot = ref.watch(healthContextSnapshotProvider).asData?.value;
    if (snapshot == null) return null;
    for (final item in snapshot.currentMedicines) {
      if (item.id == medicineId) return item;
    }
    return null;
  }

  Future<void> _cancelNotification() async {
    final id = widget.notificationId;
    if (id == null) return;
    await ref.read(localNotificationGatewayProvider).cancel(id);
  }

  Future<void> _markDose(MedicineDoseAction action) async {
    if (_submitting) return;
    final session = ref.read(authSessionProvider);
    if (!session.canAccessProtectedData) {
      if (session.isLoading) return;
      if (mounted) {
        await showAuthRequiredDialog(
          context,
          onLogin: () => requestSignIn(context),
        );
      }
      return;
    }
    final medicineId = _resolveMedicineId();
    final l10n = AppLocalizations.of(context)!;
    if (medicineId == null) {
      if (mounted) {
        unawaited(Toast.show(context, l10n.medicineDoseConfirmMissingMedicine));
      }
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(doseLogRepositoryProvider)
          .mark(
            currentMedicineId: medicineId,
            reminderId: widget.reminderId,
            scheduledTime: widget.time,
            status: action.name,
            date: widget.date,
          )
          .run();
      result.fold((failure) => throw failure, (_) {});
      ref.read(dataChangeBusProvider.notifier).emit(DataChangeTopic.doseLogs);
      await _cancelNotification();
      if (!mounted) return;
      unawaited(Toast.show(context, l10n.medicineDoseActionSavedToast));
      context.pop();
    } catch (error) {
      ref.read(talkerProvider).error('MedicineDoseConfirmPage.mark: $error');
      if (!mounted) return;
      setState(() => _submitting = false);
      unawaited(Toast.show(context, l10n.medicineDoseActionFailedToast));
    }
  }

  Future<void> _snooze() async {
    if (_submitting) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitting = true);
    final gateway = ref.read(localNotificationGatewayProvider);
    final notificationId = widget.notificationId ?? _fallbackNotificationId();
    try {
      await gateway.cancel(notificationId);
      final scheduled = await gateway.schedule(
        id: notificationId,
        title: l10n.medicineReminderNotificationDefaultTitle,
        body: l10n.medicineReminderSnoozeNotificationBody,
        scheduledAt: clock.now().add(const Duration(minutes: 15)),
        playSound: true,
        enableVibration: true,
        channelName: l10n.medicineReminderNotificationChannelName,
        channelDescription: l10n.medicineReminderNotificationChannelDescription,
        payload: ReminderNotificationPayload(
          reminderId: widget.reminderId,
          date: widget.date,
          time: widget.time,
          currentMedicineId: _resolveMedicineId(),
        ).encode(),
      );
      if (!mounted) return;
      if (!scheduled) {
        setState(() => _submitting = false);
        unawaited(Toast.show(context, l10n.medicineDoseSnoozeFailedToast));
        return;
      }
      unawaited(Toast.show(context, l10n.medicineDoseSnoozedToast));
      context.pop();
    } catch (error) {
      ref.read(talkerProvider).error('MedicineDoseConfirmPage.snooze: $error');
      if (!mounted) return;
      setState(() => _submitting = false);
      unawaited(Toast.show(context, l10n.medicineDoseSnoozeFailedToast));
    }
  }

  int _fallbackNotificationId() {
    var hash = 0x811c9dc5;
    final key = '${widget.reminderId}@${widget.date}T${widget.time}@snooze';
    for (final codeUnit in key.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final medicineId = _resolveMedicineId();
    final medicine = _resolveMedicine(medicineId);
    final medicineName = medicine?.displayName.trim();
    final dosage = [medicine?.strengthText, medicine?.doseText]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' · ');
    final typography = context.theme.typography;

    return PageScaffold(
      title: l10n.medicineDoseConfirmTitle,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: ResponsiveContentFrame(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FCard(
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicineName == null || medicineName.isEmpty
                                ? l10n.medicineGenericName
                                : medicineName,
                            style: typography.display.sm.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (dosage.isNotEmpty) ...[
                            const SizedBox(height: Spacing.xs),
                            Text(
                              dosage,
                              style: typography.body.sm.copyWith(
                                color: SemanticColor.neutral.solid(context),
                              ),
                            ),
                          ],
                          const SizedBox(height: Spacing.lg),
                          Text(
                            l10n.medicineDoseConfirmTimeLabel,
                            style: typography.body.xs.copyWith(
                              color: SemanticColor.neutral.solid(context),
                            ),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            '${widget.date} ${widget.time}',
                            style: typography.body.md.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (medicineId == null) ...[
                            const SizedBox(height: Spacing.md),
                            Text(
                              l10n.medicineDoseConfirmMissingMedicine,
                              style: typography.body.sm.copyWith(
                                color: SemanticColor.warning.solid(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.xl),
                  HitTarget(
                    child: FButton(
                      key: const Key('dose-confirm-taken'),
                      onPress: _submitting
                          ? null
                          : () =>
                                unawaited(_markDose(MedicineDoseAction.taken)),
                      child: Text(l10n.medicineDoseActionTaken),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  HitTarget(
                    child: FButton(
                      key: const Key('dose-confirm-skipped'),
                      variant: FButtonVariant.outline,
                      onPress: _submitting
                          ? null
                          : () => unawaited(
                              _markDose(MedicineDoseAction.skipped),
                            ),
                      child: Text(l10n.medicineDoseActionSkipped),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  HitTarget(
                    child: FButton(
                      key: const Key('dose-confirm-snooze'),
                      variant: FButtonVariant.ghost,
                      onPress: _submitting ? null : () => unawaited(_snooze()),
                      child: Text(l10n.medicineDoseActionSnooze),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
