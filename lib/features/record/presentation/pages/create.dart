import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/utils/image_compressor.dart';
import 'package:luminous/core/utils/record_time_format.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/core/widgets/layout/page_scaffold.dart';
import 'package:luminous/core/widgets/layout/responsive_content_frame.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/services/sleep_entry.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/utils/fast_entry_choices.dart';
import 'package:luminous/features/record/presentation/utils/sleep_formatters.dart';
import 'package:luminous/features/record/presentation/widgets/forms/form_fields.dart';
import 'package:luminous/features/record/presentation/widgets/forms/pending_image.dart';
import 'package:luminous/features/record/presentation/widgets/forms/record_create_form.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class RecordCreatePage extends HookConsumerWidget {
  const RecordCreatePage({
    super.key,
    this.initialKind,
    this.initialDate,
    this.initialTime,
  });

  final DailyRecordKind? initialKind;
  final DateTime? initialDate;
  final String? initialTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final valueController = useTextEditingController();
    final unitController = useTextEditingController();
    final noteController = useTextEditingController();
    final titleController = useTextEditingController();
    final imagePicker = useMemoized(() => ImagePicker());

    final kind = useState(initialKind ?? DailyRecordKind.water);
    final saving = useState(false);
    final selectedImage = useState<PendingDailyRecordImage?>(null);
    final valueError = useState<String?>(null);
    final titleError = useState<String?>(null);
    final seedDate = initialDate ?? clock.now();
    final recordDate = useState(
      DateTime(seedDate.year, seedDate.month, seedDate.day),
    );
    final recordTime = useState(initialTime?.trim());
    final sleepBedtime = useState<TimeOfDay?>(null);
    final sleepWakeTime = useState<TimeOfDay?>(null);
    final sleepKind = useState(SleepEntryKind.nightSleep);
    final sleepQuality = useState<String?>(null);
    final sleepDeepMinutes = useState<int?>(null);
    final sleepLightMinutes = useState<int?>(null);
    final sleepRemMinutes = useState<int?>(null);
    final moodLevel = useState<int?>(null);

    // Apply kind defaults (initState equivalent)
    useEffect(() {
      if (kind.value == DailyRecordKind.water &&
          unitController.text.trim().isEmpty) {
        unitController.text = dailyRecordWaterDefaultUnit;
      }
      return null;
    }, []);

    void applyKindDefaults(DailyRecordKind k) {
      if (k == DailyRecordKind.water && unitController.text.trim().isEmpty) {
        unitController.text = dailyRecordWaterDefaultUnit;
      }
    }

    String? optionalText(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    String? normalizedValueForKind(DailyRecordKind k) {
      if (k == DailyRecordKind.sleep) return null;
      return optionalText(valueController);
    }

    String? unitTextForKind(DailyRecordKind k) {
      final value = unitController.text.trim();
      if (value.isNotEmpty) return value;
      if (k == DailyRecordKind.water) return dailyRecordWaterDefaultUnit;
      return null;
    }

    /// 创建页可以选夜间睡眠或小睡；时段规则与快速录入一致。
    Map<String, dynamic>? sleepPayloadForKind(DailyRecordKind k) {
      if (k != DailyRecordKind.sleep) return null;
      return buildSleepPayload(
        recordDate: recordDate.value,
        bedtime: sleepBedtime.value,
        wakeTime: sleepWakeTime.value,
        kind: sleepKind.value,
        quality: sleepQuality.value,
        deepMinutes: sleepDeepMinutes.value,
        lightMinutes: sleepLightMinutes.value,
        remMinutes: sleepRemMinutes.value,
      );
    }

    /// 手动情绪记录与快捷录入写同一份结构化 `moodLevel` / `moodLabel`。
    Map<String, dynamic>? moodPayloadForKind(DailyRecordKind k) {
      if (k != DailyRecordKind.mood) return null;
      return moodPayloadForLevel(moodLevel.value);
    }

    /// 当前的睡眠草稿校验错误；非睡眠类型或草稿合法时为 null。
    SleepEntryValidationError? sleepValidationError() {
      if (kind.value != DailyRecordKind.sleep) return null;
      return validateSleepEntry(
        bedtime: sleepBedtime.value,
        wakeTime: sleepWakeTime.value,
        kind: sleepKind.value,
      );
    }

    void onKindChanged(DailyRecordKind newKind) {
      final wasWater = kind.value == DailyRecordKind.water;
      final rules = dailyRecordFormRules(newKind);
      kind.value = newKind;
      if (newKind != DailyRecordKind.water &&
          wasWater &&
          unitController.text.trim() == dailyRecordWaterDefaultUnit) {
        unitController.clear();
      }
      // Clear fields that are not applicable to the new kind to avoid
      // stale content silently reappearing when switching back.
      if (!rules.showValue) {
        valueController.clear();
      }
      if (!rules.showTitle) {
        titleController.clear();
      }
      if (!rules.showUnit &&
          unitController.text.trim() == dailyRecordWaterDefaultUnit) {
        unitController.clear();
      }
      if (newKind != DailyRecordKind.mood) {
        moodLevel.value = null;
      }
      if (newKind != DailyRecordKind.sleep) {
        sleepBedtime.value = null;
        sleepWakeTime.value = null;
        sleepKind.value = SleepEntryKind.nightSleep;
        sleepQuality.value = null;
        sleepDeepMinutes.value = null;
        sleepLightMinutes.value = null;
        sleepRemMinutes.value = null;
      }
      applyKindDefaults(newKind);
    }

    Future<void> pickAndProcessImage(ImageSource source) async {
      try {
        final image = await imagePicker.pickImage(
          source: source,
          requestFullMetadata: false,
        );
        if (image == null) return;

        final contentType = resolveImageContentType(image);
        if (contentType == null) {
          if (context.mounted) {
            await Toast.show(
              context,
              AppLocalizations.of(context)!.recordImageUnsupportedToast,
            );
          }
          return;
        }

        final rawBytes = await image.readAsBytes();
        if (!context.mounted) return;
        final compressedBytes = await ImageCompressor.compressForUpload(
          rawBytes,
        );
        selectedImage.value = PendingDailyRecordImage(
          bytes: compressedBytes,
          fileName: image.name,
          contentType: 'image/jpeg',
        );
      } catch (e) {
        ref
            .read(talkerProvider)
            .error('RecordCreatePage.pickAndProcessImage: failed: $e');
        if (context.mounted) {
          await Toast.show(
            context,
            AppLocalizations.of(context)!.recordImagePickFailedToast,
          );
        }
      }
    }

    void onPickImage() => pickAndProcessImage(ImageSource.gallery);

    void onPickFromCamera() => pickAndProcessImage(ImageSource.camera);

    void onRemoveImage() {
      selectedImage.value = null;
    }

    Future<List<DailyRecordAttachmentInput>> uploadSelectedImage() async {
      final image = selectedImage.value;
      if (image == null) return const <DailyRecordAttachmentInput>[];

      final repo = ref.read(dailyRecordRepositoryProvider);
      final result = await repo
          .uploadImage(
            DailyRecordImageUploadInput(
              bytes: image.bytes,
              contentType: image.contentType,
              sizeBytes: image.bytes.length,
              fileName: image.fileName,
            ),
          )
          .run();
      final attachment = result.fold(
        (failure) => throw failure,
        (attachment) => attachment,
      );
      return <DailyRecordAttachmentInput>[attachment];
    }

    Future<void> onSave(String dateStr) async {
      final sleepError = sleepValidationError();
      if (sleepError != null) {
        if (!context.mounted) return;
        unawaited(
          Toast.show(
            context,
            sleepEntryErrorText(AppLocalizations.of(context)!, sleepError),
          ),
        );
        return;
      }

      // ── Front-end validation for required fields ──
      final rules = dailyRecordFormRules(kind.value);
      final l10n = AppLocalizations.of(context)!;

      // Clear previous errors
      valueError.value = null;
      titleError.value = null;

      // Value field: required for water/vital/symptom/meal/activity
      if (rules.showValue) {
        final rawValue = valueController.text.trim();
        if (rawValue.isEmpty) {
          valueError.value = l10n.recordCreateValueRequiredToast;
          return;
        }
        // Numeric validation for water (must be a positive number)
        if (kind.value == DailyRecordKind.water) {
          final parsed = double.tryParse(rawValue);
          if (parsed == null || parsed <= 0) {
            valueError.value = l10n.recordCreateValueInvalidToast;
            return;
          }
        }
      }

      // Title field: required for vital/symptom/meal/note/activity; optional on
      // mood records whose structured data is the selected mood level.
      if (rules.titleRequired) {
        final rawTitle = titleController.text.trim();
        if (rawTitle.isEmpty) {
          titleError.value = l10n.recordCreateTitleRequiredToast;
          return;
        }
      }

      if (kind.value == DailyRecordKind.mood && moodLevel.value == null) {
        if (!context.mounted) return;
        unawaited(Toast.show(context, l10n.recordCreateMoodRequiredToast));
        return;
      }

      saving.value = true;
      try {
        final repo = ref.read(dailyRecordRepositoryProvider);
        final attachments = await uploadSelectedImage();
        final result = await repo
            .create(
              DailyRecordCreateInput(
                kind: kind.value,
                occurredAt: dateStr,
                occurredTime: recordTime.value,
                title: rules.showTitle ? optionalText(titleController) : null,
                value: rules.showValue
                    ? normalizedValueForKind(kind.value)
                    : null,
                unit: rules.showUnit ? unitTextForKind(kind.value) : null,
                note: optionalText(noteController),
                payload:
                    sleepPayloadForKind(kind.value) ??
                    moodPayloadForKind(kind.value),
                attachments: attachments,
              ),
            )
            .run();
        result.fold((failure) => throw failure, (_) {});
        ref
            .read(dataChangeBusProvider.notifier)
            .emit(DataChangeTopic.dailyRecords);
        if (context.mounted) {
          unawaited(
            Toast.show(
              context,
              AppLocalizations.of(context)!.recordCreateSavedToast,
            ),
          );
          context.pop();
        }
      } catch (e) {
        ref.read(talkerProvider).error('RecordCreatePage.onSave: failed: $e');
        if (context.mounted) {
          unawaited(
            Toast.show(
              context,
              AppLocalizations.of(context)!.recordCreateFailedToast,
            ),
          );
        }
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    final session = ref.watch(authSessionProvider);
    final missingHealthGaps = session.canAccessProtectedData
        ? _missingHealthGaps(
            ref.watch(healthContextSnapshotProvider).asData?.value,
          )
        : const <_HealthPromptGap>[];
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
                  ? const InlineSkeletonSection(
                      children: [
                        InlineSkeletonBlock(height: 56),
                        InlineSkeletonBlock(height: 56),
                        InlineSkeletonBlock(height: 56),
                        InlineSkeletonBlock(height: 96),
                        InlineSkeletonBlock(height: 56),
                      ],
                    )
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
      final dateStr = formatRecordDate(recordDate.value);

      final width = MediaQuery.sizeOf(context).width;
      content = ResponsiveContentFrame(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: width < Breakpoints.mobile ? Spacing.xl2 : Spacing.xl3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (missingHealthGaps.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.md,
                    Spacing.lg,
                    0,
                  ),
                  child: _HealthContextPromptCard(
                    gap: missingHealthGaps.first,
                    missingCount: missingHealthGaps.length,
                    onAction: () => unawaited(
                      pushAuthRequiredRoute(
                        context,
                        _healthPromptRoute(missingHealthGaps.first),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: RecordCreateForm(
                  kind: kind.value,
                  onKindChanged: onKindChanged,
                  valueController: valueController,
                  unitController: unitController,
                  titleController: titleController,
                  noteController: noteController,
                  valueError: valueError.value,
                  titleError: titleError.value,
                  saving: saving.value,
                  recordDate: recordDate.value,
                  recordTime: recordTime.value,
                  onDateChanged: (date) => recordDate.value = DateTime(
                    date.year,
                    date.month,
                    date.day,
                  ),
                  onTimeChanged: (time) => recordTime.value = time == null
                      ? null
                      : formatHourMinute(time.hour, time.minute),
                  sleepBedtime: sleepBedtime.value,
                  sleepWakeTime: sleepWakeTime.value,
                  sleepKind: sleepKind.value,
                  sleepQuality: sleepQuality.value,
                  sleepDeepMinutes: sleepDeepMinutes.value,
                  sleepLightMinutes: sleepLightMinutes.value,
                  sleepRemMinutes: sleepRemMinutes.value,
                  onSleepKindChanged: (v) => sleepKind.value = v,
                  onBedtimeChanged: (v) => sleepBedtime.value = v,
                  onWakeTimeChanged: (v) => sleepWakeTime.value = v,
                  onQualityChanged: (v) => sleepQuality.value = v,
                  onDeepMinutesChanged: (v) => sleepDeepMinutes.value = v,
                  onLightMinutesChanged: (v) => sleepLightMinutes.value = v,
                  onRemMinutesChanged: (v) => sleepRemMinutes.value = v,
                  moodLevel: moodLevel.value,
                  onMoodLevelChanged: (v) => moodLevel.value = v,
                  selectedImageBytes: selectedImage.value?.bytes,
                  selectedImageFileName: selectedImage.value?.fileName,
                  onPickImage: onPickImage,
                  onPickFromCamera: onPickFromCamera,
                  onRemoveImage: onRemoveImage,
                  onSave: () => onSave(dateStr),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PageScaffold(
      title: l10n.recordAddAction,
      child: PopScope(
        canPop: !_isDirty(
          valueController: valueController,
          unitController: unitController,
          noteController: noteController,
          titleController: titleController,
          selectedImage: selectedImage.value,
          moodLevel: moodLevel.value,
        ),
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final shouldPop = await _confirmDiscardChanges(context);
          if (shouldPop && context.mounted) {
            context.pop();
          }
        },
        child: SingleChildScrollView(child: content),
      ),
    );
  }

  static bool _isDirty({
    required TextEditingController valueController,
    required TextEditingController unitController,
    required TextEditingController noteController,
    required TextEditingController titleController,
    required PendingDailyRecordImage? selectedImage,
    int? moodLevel,
  }) {
    return valueController.text.trim().isNotEmpty ||
        unitController.text.trim().isNotEmpty ||
        noteController.text.trim().isNotEmpty ||
        titleController.text.trim().isNotEmpty ||
        selectedImage != null ||
        moodLevel != null;
  }

  static Future<bool> _confirmDiscardChanges(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showAppDialog<bool>(
      context: context,
      // 短内容走 DialogShell 默认滚动:窄屏 + 大字号下不会底溢。
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recordDiscardChangesTitle,
            style: dialogContext.theme.dialogStyle.titleTextStyle,
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.recordDiscardChangesMessage,
            style: dialogContext.theme.dialogStyle.bodyTextStyle,
          ),
          const SizedBox(height: Spacing.xl),
          // 按钮是固有宽度:Row 会先给它们无界主轴约束、把右缘顶出弹窗。
          DialogActionRow(
            actions: [
              DialogActionButton(
                label: l10n.authCancelAction,
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.of(dialogContext).pop(false),
              ),
              DialogActionButton(
                label: l10n.recordDiscardChangesAction,
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.of(dialogContext).pop(true),
              ),
            ],
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static String? resolveImageContentType(XFile image) {
    final mimeType = image.mimeType?.trim().toLowerCase();
    if (allowedImageContentTypes.contains(mimeType)) return mimeType;

    final name = image.name.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    if (name.endsWith('.gif')) return 'image/gif';
    return null;
  }
}

enum _HealthPromptGap {
  birthDate,
  height,
  sexAtBirth,
  weight,
  allergy,
  medicine,
}

List<_HealthPromptGap> _missingHealthGaps(HealthContextSnapshot? snapshot) {
  if (snapshot == null) return const <_HealthPromptGap>[];
  final profile = snapshot.profile;
  final summary = snapshot.summary;
  return <_HealthPromptGap>[
    if (profile.birthDate?.isNotEmpty != true) _HealthPromptGap.birthDate,
    if (profile.heightCm == null) _HealthPromptGap.height,
    if (profile.sexAtBirth == null) _HealthPromptGap.sexAtBirth,
    if (profile.weightKg == null) _HealthPromptGap.weight,
    if (summary.activeAllergyCount == 0) _HealthPromptGap.allergy,
    if (summary.currentMedicineCount == 0) _HealthPromptGap.medicine,
  ];
}

String _healthPromptRoute(_HealthPromptGap gap) {
  return switch (gap) {
    _HealthPromptGap.birthDate => Routes.profileField('birthDate'),
    _HealthPromptGap.height => Routes.profileField('height'),
    _HealthPromptGap.sexAtBirth => Routes.profileField('sexAtBirth'),
    _HealthPromptGap.weight => Routes.profileField('weight'),
    _HealthPromptGap.allergy => Routes.mineAllergyNew,
    _HealthPromptGap.medicine => Routes.mineMedicineNew,
  };
}

String _healthPromptLabel(AppLocalizations l10n, _HealthPromptGap gap) {
  return switch (gap) {
    _HealthPromptGap.birthDate => l10n.mineCompletenessGapBirthDate,
    _HealthPromptGap.height => l10n.mineCompletenessGapHeight,
    _HealthPromptGap.sexAtBirth => l10n.mineCompletenessGapSexAtBirth,
    _HealthPromptGap.weight => l10n.mineCompletenessGapWeight,
    _HealthPromptGap.allergy => l10n.mineCompletenessGapAllergy,
    _HealthPromptGap.medicine => l10n.mineCompletenessGapMedicine,
  };
}

class _HealthContextPromptCard extends StatelessWidget {
  const _HealthContextPromptCard({
    required this.gap,
    required this.missingCount,
    required this.onAction,
  });

  final _HealthPromptGap gap;
  final int missingCount;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  SemanticIcons.profileArchiveBasic,
                  size: IconSizeTokens.lg,
                  color: SemanticColor.primary.solid(context),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.mineCompletenessGapTitle,
                        style: typography.body.md.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        l10n.recordHealthContextPromptBody(
                          missingCount,
                          _healthPromptLabel(l10n, gap),
                        ),
                        style: typography.body.sm.copyWith(
                          color: SemanticColor.neutral.solid(context),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: HitTarget(
                child: FButton(
                  key: const Key('record-health-prompt-action'),
                  variant: FButtonVariant.outline,
                  mainAxisSize: MainAxisSize.min,
                  onPress: onAction,
                  child: Text(l10n.mineCompletenessGapAction),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
