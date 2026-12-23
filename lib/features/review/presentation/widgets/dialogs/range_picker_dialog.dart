import 'package:clock/clock.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/widgets/common/control/divider.dart';
import 'package:luminous/core/widgets/common/dialog/dialog_shell.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the calendar date-range picker.
///
/// On mobile this opens as a bottom sheet; on desktop as a centered dialog.
/// Used by [ReviewRangeMenu] when the user selects the "custom" option.
Future<ReviewDashboardQuery?> showReviewCalendarPicker(
  BuildContext context, {
  required ReviewDashboardQuery selectedQuery,
}) {
  final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
  final l10n = context.l10n;
  return isDesktop
      ? _showCalendarDialog(context, l10n, selectedQuery)
      : _showCalendarBottomSheet(context, l10n, selectedQuery);
}

Future<ReviewDashboardQuery?> showReviewRangePickerDialog(
  BuildContext context, {
  required ReviewDashboardQuery selectedQuery,
}) {
  final l10n = context.l10n;
  final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  // On mobile use a bottom sheet to avoid dialog-in-dialog; on desktop keep
  // the centered FDialog.
  if (!isDesktop) {
    return _showMobileRangePicker(context, l10n, selectedQuery);
  }

  return showAppDialog<ReviewDashboardQuery>(
    context: context,
    // 日历面板高度固定:保留 scrollable: false(外层滚动会抢走日历翻页),
    // 按「标题 + 360dp 日历 + 按钮行 + 弹窗内边距」给出留裕量的上限,
    // 满足 DialogShell 断言。
    maxHeight: 560,
    scrollable: false,
    builder: (dialogContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.reviewRangePickerTitle,
          style: dialogContext.theme.dialogStyle.titleTextStyle,
        ),
        const SizedBox(height: Spacing.lg),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RangeOptionTile(
              label: l10n.reviewRangeLast7Days,
              selected: selectedQuery.range == ReviewDashboardRange.last7Days,
              onTap: () => Navigator.of(dialogContext).pop(
                const ReviewDashboardQuery(
                  range: ReviewDashboardRange.last7Days,
                ),
              ),
            ),
            _RangeOptionTile(
              label: l10n.reviewRangeLast30Days,
              selected: selectedQuery.range == ReviewDashboardRange.last30Days,
              onTap: () => Navigator.of(dialogContext).pop(
                const ReviewDashboardQuery(
                  range: ReviewDashboardRange.last30Days,
                ),
              ),
            ),
            _RangeOptionTile(
              label: l10n.reviewRangeCustom,
              selected: selectedQuery.range == ReviewDashboardRange.custom,
              onTap: () async {
                final picked = await _showCalendarDialog(
                  dialogContext,
                  l10n,
                  selectedQuery,
                );
                if (picked != null && dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(picked);
                }
              },
            ),
          ],
        ),
      ],
    ),
  );
}

Future<ReviewDashboardQuery?> _showMobileRangePicker(
  BuildContext context,
  AppLocalizations l10n,
  ReviewDashboardQuery selectedQuery,
) async {
  return showFSheet<ReviewDashboardQuery>(
    context: context,
    side: FLayout.btt,
    builder: (sheetContext) {
      return SheetSurface(
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.reviewRangePickerTitle,
                        style: context.theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FButton.icon(
                      variant: FButtonVariant.ghost,
                      onPress: () => Navigator.of(sheetContext).pop(),
                      child: const Icon(
                        SemanticIcons.actionClose,
                        size: IconSizeTokens.md,
                      ),
                    ),
                  ],
                ),
              ),
              const AppDivider(),
              _RangeOptionTile(
                label: l10n.reviewRangeLast7Days,
                selected: selectedQuery.range == ReviewDashboardRange.last7Days,
                onTap: () => Navigator.of(sheetContext).pop(
                  const ReviewDashboardQuery(
                    range: ReviewDashboardRange.last7Days,
                  ),
                ),
              ),
              _RangeOptionTile(
                label: l10n.reviewRangeLast30Days,
                selected:
                    selectedQuery.range == ReviewDashboardRange.last30Days,
                onTap: () => Navigator.of(sheetContext).pop(
                  const ReviewDashboardQuery(
                    range: ReviewDashboardRange.last30Days,
                  ),
                ),
              ),
              _RangeOptionTile(
                label: l10n.reviewRangeCustom,
                selected: selectedQuery.range == ReviewDashboardRange.custom,
                onTap: () async {
                  final picked = await _showCalendarBottomSheet(
                    sheetContext,
                    l10n,
                    selectedQuery,
                  );
                  if (picked != null && sheetContext.mounted) {
                    Navigator.of(sheetContext).pop(picked);
                  }
                },
              ),
              const SizedBox(height: Spacing.lg),
            ],
          ),
        ),
      );
    },
  );
}

/// Calendar picker shown as a bottom sheet on mobile (avoids dialog-in-dialog).
Future<ReviewDashboardQuery?> _showCalendarBottomSheet(
  BuildContext context,
  AppLocalizations l10n,
  ReviewDashboardQuery selectedQuery,
) async {
  final now = clock.now();
  final today = DateTime(now.year, now.month, now.day);
  final monthEnd = DateTime(today.year, today.month + 1, 0);
  final initialRange = selectedQuery.isCustom
      ? (selectedQuery.startDate!, selectedQuery.endDate!)
      : (today.subtract(const Duration(days: 7)), today);
  final rangeController = FDateSelectionController.range(initial: initialRange);

  try {
    final picked = await showFSheet<(DateTime, DateTime)?>(
      context: context,
      side: FLayout.btt,
      // 日历固定 360 高 + 标题/按钮，超过 showFSheet 默认的 0.85 屏高上限
      // （852dp 屏上只有 ~720dp，日历 sheet 曾因此底部溢出 101px）。
      mainAxisMaxRatio: 0.95,
      builder: (sheetContext) {
        return SheetSurface(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 360,
                      // 同 showForuiDatePicker:日历固有宽度为 `7 × daySize`(触摸端 308dp),
                      // 窄屏弹窗压窄它会让头部/日期列右溢出;改为横向可滚动,宽度不再被压缩。
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: FCalendar.grid(
                          control: FGridCalendarControl(
                            start: DateTime(2020),
                            end: monthEnd,
                            today: today,
                            initial: DateTime(
                              initialRange.$1.year,
                              initialRange.$1.month,
                            ),
                          ),
                          selectionControl: FDateSelectionControl.managedRange(
                            controller: rangeController,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.lg),
                    DialogActionRow(
                      actions: [
                        DialogActionButton(
                          label: l10n.commonCancel,
                          variant: FButtonVariant.ghost,
                          onPress: () => Navigator.of(sheetContext).pop(null),
                        ),
                        DialogActionButton(
                          label: l10n.commonConfirm,
                          onPress: () => Navigator.of(
                            sheetContext,
                          ).pop(rangeController.value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (picked == null) return null;
    final clampedEnd = picked.$2.isAfter(today) ? today : picked.$2;
    return ReviewDashboardQuery(
      range: ReviewDashboardRange.custom,
      startDate: picked.$1,
      endDate: clampedEnd,
    );
  } finally {
    rangeController.dispose();
  }
}

/// Calendar picker shown as a dialog on desktop.
Future<ReviewDashboardQuery?> _showCalendarDialog(
  BuildContext context,
  AppLocalizations l10n,
  ReviewDashboardQuery selectedQuery,
) async {
  final now = clock.now();
  final today = DateTime(now.year, now.month, now.day);
  final monthEnd = DateTime(today.year, today.month + 1, 0);
  final initialRange = selectedQuery.isCustom
      ? (selectedQuery.startDate!, selectedQuery.endDate!)
      : (today.subtract(const Duration(days: 7)), today);
  final rangeController = FDateSelectionController.range(initial: initialRange);

  try {
    final picked = await showFDialog<(DateTime, DateTime)?>(
      context: context,
      builder: (calendarContext, style, animation) => DialogShell(
        maxWidth: LayoutScaleResolver.dialogMaxWidthFor(
          MediaQuery.sizeOf(context).width,
        ),
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 360,
              child: FCalendar.grid(
                control: FGridCalendarControl(
                  start: DateTime(2020),
                  end: monthEnd,
                  today: today,
                  initial: DateTime(
                    initialRange.$1.year,
                    initialRange.$1.month,
                  ),
                ),
                selectionControl: FDateSelectionControl.managedRange(
                  controller: rangeController,
                ),
              ),
            ),
            const SizedBox(height: Spacing.lg),
            DialogActionRow(
              actions: [
                DialogActionButton(
                  label: l10n.commonCancel,
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.of(calendarContext).pop(null),
                ),
                DialogActionButton(
                  label: l10n.commonConfirm,
                  onPress: () =>
                      Navigator.of(calendarContext).pop(rangeController.value),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (picked == null) return null;
    final clampedEnd = picked.$2.isAfter(today) ? today : picked.$2;
    return ReviewDashboardQuery(
      range: ReviewDashboardRange.custom,
      startDate: picked.$1,
      endDate: clampedEnd,
    );
  } finally {
    rangeController.dispose();
  }
}

class _RangeOptionTile extends StatelessWidget {
  const _RangeOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;

    return FTappable(
      onPress: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(child: Text(label, style: typography.body.md)),
            if (selected)
              Icon(
                SemanticIcons.statusDone,
                color: SemanticColor.primary.solid(context),
                size: IconSizeTokens.md,
              ),
          ],
        ),
      ),
    );
  }
}
