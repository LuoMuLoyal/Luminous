// Vendored from MalicKAbdullah/dosewise (MIT License).
// Source: lib/src/features/stats/widgets/adherence_heatmap.dart
// Copyright (c) 2026 Abdullah Malik — see THIRD_PARTY_NOTICES.md.
// Adapted for Luminous: DoseWise tokens/models replaced with Luminous
// SemanticColor/Spacing/typography and RecordCalendarDay; day taps select the
// record date. Layout, intensity ramp, legend and contrast logic are preserved.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/labels/copy.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Month calendar colored by daily record activity.
///
/// No records → neutral, recorded day → primary ramp by marker count; today /
/// selected day get an outline. Tap a day to select that record date.
class RecordHeatmap extends StatelessWidget {
  const RecordHeatmap({
    super.key,
    required this.days,
    required this.month,
    required this.l10n,
    this.onDayTap,
  });

  final List<RecordCalendarDay> days;
  final DateTime month;
  final AppLocalizations l10n;
  final ValueChanged<DateTime>? onDayTap;

  static const _weekdayKeys = <RecordCopyKey>[
    RecordCopyKey.weekdayMon,
    RecordCopyKey.weekdayTue,
    RecordCopyKey.weekdayWed,
    RecordCopyKey.weekdayThu,
    RecordCopyKey.weekdayFri,
    RecordCopyKey.weekdaySat,
    RecordCopyKey.weekdaySun,
  ];

  @override
  Widget build(BuildContext context) {
    final byDay = <int, RecordCalendarDay>{
      for (final day in days)
        if (day.inMonth) day.day: day,
    };
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - DateTime.monday;
    final cells = <RecordCalendarDay?>[
      ...List<RecordCalendarDay?>.filled(leading, null),
      for (var d = 1; d <= daysInMonth; d++) byDay[d],
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final typography = context.theme.typography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recordHeatmapTitle,
          style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            for (final key in _weekdayKeys)
              Expanded(
                child: Center(
                  child: Text(
                    recordCopy(l10n, key),
                    style: typography.body.xs.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        for (var week = 0; week < cells.length ~/ 7; week++)
          Padding(
            padding: EdgeInsets.only(top: week == 0 ? 0 : Spacing.xs),
            child: Row(
              children: [
                for (var i = week * 7; i < week * 7 + 7; i++)
                  Expanded(
                    child: _HeatmapCell(
                      day: cells[i],
                      month: month,
                      l10n: l10n,
                      onTap: onDayTap,
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: Spacing.md),
        _Legend(l10n: l10n),
      ],
    );
  }
}

/// Section adapter for the `calendar.heatmap` component.
class RecordHeatmapSection extends ConsumerWidget {
  const RecordHeatmapSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null) return const SizedBox.shrink();
    return FCard(
      key: const Key('record-heatmap-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: RecordHeatmap(
          days: dashboard.monthDays,
          month: dashboard.selectedDate,
          l10n: context.l10n,
          onDayTap: (date) =>
              ref.read(selectedRecordDateProvider.notifier).setDate(date),
        ),
      ),
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({
    required this.day,
    required this.month,
    required this.l10n,
    required this.onTap,
  });

  final RecordCalendarDay? day;
  final DateTime month;
  final AppLocalizations l10n;
  final ValueChanged<DateTime>? onTap;

  @override
  Widget build(BuildContext context) {
    final data = day;
    if (data == null) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }

    final theme = Theme.of(context);
    final accent = SemanticColor.primary.solid(context);
    final hasData = data.markers.isNotEmpty || data.hasAlert;
    final intensity = hasData
        ? (0.18 + 0.22 * (data.markers.length + (data.hasAlert ? 1 : 0))).clamp(
            0.0,
            1.0,
          )
        : null;
    final background = intensity == null
        ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.8)
        : accent.withValues(alpha: 0.15 + 0.85 * intensity);
    final foreground = intensity == null
        ? theme.colorScheme.onSurfaceVariant
        : SemanticColor.neutral.foreground(context);

    final date = DateTime(month.year, month.month, data.day);
    final label = '$date';

    return Semantics(
      button: onTap != null,
      selected: data.selected,
      label: label,
      child: AspectRatio(
        aspectRatio: 1,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Spacing.sm),
            ),
            clipBehavior: Clip.antiAlias,
            child: FTappable(
              onPress: onTap == null ? null : () => onTap!(date),
              child: Container(
                alignment: Alignment.center,
                decoration: data.selected
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(Spacing.sm),
                        border: Border.all(color: accent, width: 1.6),
                      )
                    : null,
                child: Text(
                  '${data.day}',
                  style: context.theme.typography.body.sm.copyWith(
                    color: foreground,
                    fontWeight: data.selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = SemanticColor.primary.solid(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(l10n.recordHeatmapLess, style: theme.textTheme.labelSmall),
        const SizedBox(width: Spacing.sm),
        for (final alpha in const [0.15, 0.36, 0.57, 0.79, 1.0])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        const SizedBox(width: Spacing.sm),
        Text(l10n.recordHeatmapMore, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
