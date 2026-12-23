import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/providers/session/session_snapshot.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/control/icon_action_button.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/record/domain/constants/display_format.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/entities/type_mapping.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/mini_trend.dart';
import 'package:luminous/features/record/presentation/widgets/sections/detail/timeline_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/chart.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/coverage_row.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/labels.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Inline, collapsible mini trend card for the record surface.
///
/// Sits between quick entry and the type filter. Defaults to one compact
/// coverage line; expanding reveals the category picker and a single-category
/// chart. All data is loaded by [miniTrendProvider]; the card never fetches
/// itself and stays hidden for signed-out preview.
class MiniTrendPanel extends ConsumerStatefulWidget {
  const MiniTrendPanel({super.key});

  @override
  ConsumerState<MiniTrendPanel> createState() => _MiniTrendPanelState();
}

class _MiniTrendPanelState extends ConsumerState<MiniTrendPanel> {
  bool _expanded = false;
  DailyRecordKind? _selectedKind;

  /// Last successful report so a week/month switch keeps the old chart visible
  /// while the new window loads instead of flashing a skeleton.
  RecordTrendReport? _lastReport;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionSnapshotProvider);
    if (session.isConfirmedSignedOut) return const SizedBox.shrink();

    final trend = ref.watch(miniTrendProvider);
    final period = ref.watch(recordTrendPeriodProvider);
    final latest = trend.value;
    if (latest != null) _lastReport = latest;
    final report = latest ?? _lastReport;
    final l10n = context.l10n;

    final Widget body;
    if (report == null && trend.hasError) {
      body = Padding(
        padding: const EdgeInsets.only(top: Spacing.lg),
        child: _ErrorRow(
          l10n: l10n,
          onRetry: () => ref.invalidate(miniTrendProvider),
        ),
      );
    } else if (report == null && trend.isLoading) {
      body = _LoadingBody(l10n: l10n);
    } else if (report != null && report.allInsufficient) {
      body = Padding(
        padding: const EdgeInsets.only(top: Spacing.lg),
        child: _GuidanceRow(
          report: report,
          l10n: l10n,
          onLog: () => _openCreate(context),
        ),
      );
    } else if (report != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Spacing.md),
          if (!_expanded)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.xs),
              child: _CollapsedSummary(report: report, l10n: l10n),
            )
          else ...[
            MiniTrendCoverageRow(
              aggregates: report.aggregates,
              selectedKind: _effectiveKind(report),
              onSelected: (kind) => setState(() => _selectedKind = kind),
              l10n: l10n,
            ),
            const SizedBox(height: Spacing.md),
            _expandedDetail(context, report, l10n),
          ],
        ],
      );
    } else {
      body = const SizedBox.shrink();
    }

    return FCard(
      key: const Key('mini-trend-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              expanded: _expanded,
              report: report,
              period: period,
              l10n: l10n,
              onPeriodChanged: (next) =>
                  ref.read(recordTrendPeriodProvider.notifier).setPeriod(next),
              onToggle: report != null && !report.allInsufficient
                  ? () => setState(() => _expanded = !_expanded)
                  : null,
            ),
            body,
            if (report != null && trend.isLoading)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Semantics(
                  label: l10n.commonStatusRefreshing,
                  child: const InlineSkeletonBlock(
                    key: Key('mini-trend-refreshing'),
                    height: 2,
                  ),
                ),
              ),
            if (report != null && trend.hasError)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.md),
                child: _ErrorRow(
                  l10n: l10n,
                  onRetry: () => ref.invalidate(miniTrendProvider),
                ),
              ),
          ],
        ),
      ),
    );
  }

  DailyRecordKind _effectiveKind(RecordTrendReport report) {
    final selected = _selectedKind;
    if (selected != null && report.aggregateFor(selected) != null) {
      return selected;
    }
    for (final aggregate in report.aggregates) {
      if (aggregate.hasEnoughData) return aggregate.kind;
    }
    return report.firstWithData?.kind ?? report.aggregates.first.kind;
  }

  Widget _expandedDetail(
    BuildContext context,
    RecordTrendReport report,
    AppLocalizations l10n,
  ) {
    final kind = _effectiveKind(report);
    final selected = report.aggregateFor(kind) ?? report.aggregates.first;
    final rangeLabel = recordTrendRangeLabel(
      l10n,
      isWeek: report.period == RecordTrendPeriod.week,
    );
    final colors = context.theme.colors;
    final label = recordTrendKindLabel(l10n, selected.kind);

    if (!selected.hasEnoughData) {
      final remaining = math.max(0, 2 - selected.recordedDays);
      final proof = selected.recordedDays == 0
          ? l10n.recordMiniTrendNoData
          : l10n.recordMiniTrendRecordedDays(
              selected.recordedDays,
              selected.totalDays,
            );
      final hint = remaining > 0
          ? l10n.recordMiniTrendInsufficientHint(remaining)
          : l10n.recordMiniTrendInsufficient;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label · $rangeLabel',
            style: context.theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Row(
            children: [
              Icon(
                SemanticIcons.statusCoverageGap,
                size: IconSizeTokens.sm,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  '$proof · $hint',
                  style: context.theme.typography.body.xs.copyWith(
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    final mean = selected.mean;
    final delta = selected.delta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: Text(
                  '$label · $rangeLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (mean != null) ...[
                const SizedBox(width: Spacing.md),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.hasBoundedWidth
                        ? constraints.maxWidth * 0.5
                        : 160,
                  ),
                  child: Text(
                    l10n.recordMiniTrendMean(
                      recordTrendValueLabel(l10n, selected.kind, mean),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.theme.typography.body.xs.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // Clearance for the top y-axis tick, which draws centered on the
        // chart's top gridline and would otherwise touch the title row.
        const SizedBox(height: Spacing.lg),
        MiniTrendChart(aggregate: selected, rangeLabel: rangeLabel, l10n: l10n),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.recordMiniTrendRecordedDays(
                selected.recordedDays,
                selected.totalDays,
              ),
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
            if (delta != null)
              Text(
                recordTrendDeltaLabel(l10n, selected.kind, delta),
                style: context.theme.typography.body.xs.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            Text(
              l10n.recordMiniTrendGapNote,
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: _TextActionButton(
            key: const Key('mini-trend-view-all'),
            label: l10n.recordMiniTrendViewAll,
            showTrailingChevron: true,
            onPress: () => _viewAll(selected.kind),
          ),
        ),
      ],
    );
  }

  void _viewAll(DailyRecordKind kind) {
    ref
        .read(selectedRecordFilterProvider.notifier)
        .setFilter(recordEntryTypeForDailyRecordKind(kind));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchorContext = recordTimelineScrollAnchor.currentContext;
      if (anchorContext == null || !anchorContext.mounted) return;
      if (Scrollable.maybeOf(anchorContext) == null) return;
      unawaited(
        Scrollable.ensureVisible(
          anchorContext,
          duration: DurationTokens.widgetStandard,
          curve: MotionTokens.standard,
          alignment: 0.05,
        ),
      );
    });
  }

  void _openCreate(BuildContext context) {
    final selectedDate = ref.read(selectedRecordDateProvider);
    unawaited(
      pushAuthRequiredRoute(
        context,
        Uri(
          path: '/record/create',
          queryParameters: {'date': formatRecordDateKey(selectedDate)},
        ).toString(),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.expanded,
    required this.report,
    required this.period,
    required this.l10n,
    required this.onPeriodChanged,
    required this.onToggle,
  });

  final bool expanded;
  final RecordTrendReport? report;
  final RecordTrendPeriod period;
  final AppLocalizations l10n;
  final ValueChanged<RecordTrendPeriod> onPeriodChanged;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          SemanticIcons.recordMiniTrend,
          size: IconSizeTokens.md,
          color: SemanticColor.primary.solid(context),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.recordMiniTrendTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: Spacing.xs),
        _PeriodSwitch(period: period, l10n: l10n, onChanged: onPeriodChanged),
        if (onToggle != null)
          IconActionButton(
            key: const Key('mini-trend-toggle'),
            tooltip: expanded
                ? l10n.recordMiniTrendCollapseHint
                : l10n.recordMiniTrendExpandHint,
            icon: expanded
                ? SemanticIcons.actionCollapse
                : SemanticIcons.actionExpand,
            onTap: onToggle,
          ),
        if (report == null && onToggle == null)
          const SizedBox(width: Spacing.xs),
      ],
    );
  }
}

class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({
    required this.period,
    required this.l10n,
    required this.onChanged,
  });

  final RecordTrendPeriod period;
  final AppLocalizations l10n;
  final ValueChanged<RecordTrendPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PeriodButton(
          key: const Key('mini-trend-period-week'),
          label: l10n.recordMiniTrendPeriodWeek,
          selected: period == RecordTrendPeriod.week,
          onPress: () => onChanged(RecordTrendPeriod.week),
        ),
        const SizedBox(width: Spacing.xs),
        _PeriodButton(
          key: const Key('mini-trend-period-month'),
          label: l10n.recordMiniTrendPeriodMonth,
          selected: period == RecordTrendPeriod.month,
          onPress: () => onChanged(RecordTrendPeriod.month),
        ),
      ],
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final fontSize = context.theme.typography.body.xs.fontSize;
    return Semantics(
      selected: selected,
      button: true,
      child: HitTarget(
        child: FButton(
          variant: selected ? FButtonVariant.primary : FButtonVariant.outline,
          size: FButtonSizeVariant.xs,
          mainAxisSize: MainAxisSize.min,
          onPress: onPress,
          child: Text(label, maxLines: 1, style: TextStyle(fontSize: fontSize)),
        ),
      ),
    );
  }
}

class _CollapsedSummary extends StatelessWidget {
  const _CollapsedSummary({required this.report, required this.l10n});

  final RecordTrendReport report;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final tracked = report.aggregates
        .where((aggregate) => aggregate.recordedDays > 0)
        .toList(growable: false);
    if (tracked.isEmpty) {
      return Text(
        l10n.recordMiniTrendNoData,
        style: context.theme.typography.body.xs.copyWith(
          color: SemanticColor.neutral.solid(context),
        ),
      );
    }
    return SingleChildScrollView(
      key: const PageStorageKey<String>('mini-trend-collapsed-summary'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < tracked.length; index++) ...[
            if (index > 0) const SizedBox(width: Spacing.md),
            _CoverageSummaryItem(aggregate: tracked[index], l10n: l10n),
          ],
        ],
      ),
    );
  }
}

class _CoverageSummaryItem extends StatelessWidget {
  const _CoverageSummaryItem({required this.aggregate, required this.l10n});

  final RecordTrendAggregate aggregate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final muted = SemanticColor.neutral.solid(context);
    final style = context.theme.typography.body.xs.copyWith(color: muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          recordTrendKindIcon(aggregate.kind),
          size: IconSizeTokens.xs,
          color: muted,
        ),
        const SizedBox(width: Spacing.xs),
        Text(
          '${recordTrendKindLabel(l10n, aggregate.kind)} '
          '${l10n.recordMiniTrendCoverage(aggregate.recordedDays, aggregate.totalDays)}',
          maxLines: 1,
          style: style,
        ),
      ],
    );
  }
}

class _GuidanceRow extends StatelessWidget {
  const _GuidanceRow({
    required this.report,
    required this.l10n,
    required this.onLog,
  });

  final RecordTrendReport report;
  final AppLocalizations l10n;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    var maxRecorded = 0;
    for (final aggregate in report.aggregates) {
      maxRecorded = math.max(maxRecorded, aggregate.recordedDays);
    }
    final remaining = math.max(0, 2 - maxRecorded);
    final text = maxRecorded == 0
        ? l10n.recordMiniTrendInsufficient
        : '${l10n.recordMiniTrendRecordedDays(maxRecorded, report.period.days)}'
              ' · ${l10n.recordMiniTrendInsufficientHint(remaining)}';
    return Row(
      children: [
        Icon(
          SemanticIcons.statusCoverageGap,
          size: IconSizeTokens.sm,
          color: SemanticColor.neutral.solid(context),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Text(
            text,
            style: context.theme.typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        _TextActionButton(
          key: const Key('mini-trend-log'),
          label: l10n.recordMiniTrendLogAction,
          onPress: onLog,
        ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.lg),
      child: Semantics(
        label: l10n.commonStatusRefreshing,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InlineSkeletonBlock(height: 14, widthFactor: 0.55),
            SizedBox(height: Spacing.md),
            InlineSkeletonBlock(height: 56),
          ],
        ),
      ),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          SemanticIcons.statusWarning,
          size: IconSizeTokens.sm,
          color: SemanticColor.warning.solid(context),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Text(
            l10n.recordMiniTrendLoadError,
            style: context.theme.typography.body.xs,
          ),
        ),
        const SizedBox(width: Spacing.sm),
        _TextActionButton(
          key: const Key('mini-trend-retry'),
          label: l10n.commonRetry,
          onPress: onRetry,
        ),
      ],
    );
  }
}

class _TextActionButton extends StatelessWidget {
  const _TextActionButton({
    super.key,
    required this.label,
    required this.onPress,
    this.showTrailingChevron = false,
  });

  final String label;
  final VoidCallback onPress;
  final bool showTrailingChevron;

  @override
  Widget build(BuildContext context) {
    final tint = SemanticColor.primary.solid(context);
    return HitTarget(
      child: FButton(
        variant: FButtonVariant.ghost,
        size: FButtonSizeVariant.xs,
        mainAxisSize: MainAxisSize.min,
        onPress: onPress,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.theme.typography.body.sm.fontSize,
                  fontWeight: FontWeight.w700,
                  color: tint,
                ),
              ),
            ),
            if (showTrailingChevron) ...[
              const SizedBox(width: Spacing.xs),
              ExcludeSemantics(
                child: Icon(
                  SemanticIcons.actionNext,
                  size: IconSizeTokens.xs,
                  color: tint,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
