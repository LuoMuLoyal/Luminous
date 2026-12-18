import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/utils/review_formatters.dart';
import 'package:luminous/features/review/presentation/widgets/shared/section_models.dart';
import 'package:luminous/features/review/presentation/widgets/shared/top_bar.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ReviewTrendSection extends StatelessWidget {
  const ReviewTrendSection({
    super.key,
    required this.trends,
    required this.selectedQuery,
    required this.onQueryChanged,
    required this.l10n,
    required this.startDate,
    this.showRangePill = true,
    this.selectedKind,
    this.onKindChanged,
  });

  final List<ReviewTrendSeries> trends;
  final ReviewDashboardQuery selectedQuery;
  final ValueChanged<ReviewDashboardQuery> onQueryChanged;
  final AppLocalizations l10n;
  final String startDate;
  final bool showRangePill;

  /// 当前选中的趋势维度（覆盖概览行联动）；null 时趋势卡内部默认第一个
  /// 有数据的维度。
  final ReviewDataKind? selectedKind;

  /// 维度切换回调（覆盖概览行联动）；与 [selectedKind] 同时提供时趋势卡
  /// 变受控（`FTabControl.lifted`），否则沿用内部自带切换。
  final ValueChanged<ReviewDataKind>? onKindChanged;

  @override
  Widget build(BuildContext context) {
    final allEmpty = trends.isEmpty || _allSeriesEmpty(trends);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                l10n.reviewTrendSectionTitle,
                style: context.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (showRangePill)
              ReviewRangeMenu(
                selectedQuery: selectedQuery,
                onQueryChanged: onQueryChanged,
              ),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        Semantics(
          label: _buildSemanticsLabel(l10n),
          child: allEmpty
              ? _TrendEmptyState(l10n: l10n)
              : _TrendTabs(
                  trends: trends,
                  startDate: startDate,
                  l10n: l10n,
                  selectedKind: selectedKind,
                  onKindChanged: onKindChanged,
                ),
        ),
      ],
    );
  }

  String _buildSemanticsLabel(AppLocalizations l10n) {
    final parts = <String>[l10n.reviewTrendSectionTitle];
    for (final series in trends) {
      parts.add(
        '${reviewMetricTitle(l10n, series.kind)}: ${series.currentValue}${series.unit}',
      );
    }
    return parts.join(', ');
  }
}

// ---------------------------------------------------------------------------
// Tabs-based metric selector + single-line chart

class _TrendTabs extends StatelessWidget {
  const _TrendTabs({
    required this.trends,
    required this.startDate,
    required this.l10n,
    this.selectedKind,
    this.onKindChanged,
  });

  final List<ReviewTrendSeries> trends;
  final String startDate;
  final AppLocalizations l10n;
  final ReviewDataKind? selectedKind;
  final ValueChanged<ReviewDataKind>? onKindChanged;

  @override
  Widget build(BuildContext context) {
    // 受控模式：覆盖概览行点击联动时，用 lifted control 同步外部选中维度。
    final controlled = selectedKind != null && onKindChanged != null;
    final selectedIndex = trends.indexWhere((s) => s.kind == selectedKind);

    return FTabs(
      control: controlled
          ? FTabControl.lifted(
              index: selectedIndex < 0 ? 0 : selectedIndex,
              onChange: (index) {
                if (index >= 0 && index < trends.length) {
                  onKindChanged!.call(trends[index].kind);
                }
              },
            )
          : const FTabControl.managed(),
      children: [
        for (final series in trends)
          FTabEntry(
            label: Text(reviewMetricTitle(l10n, series.kind)),
            child: _SingleTrendChart(
              series: series,
              startDate: startDate,
              l10n: l10n,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Single-line chart for one metric — shows actual Y-axis values

class _SingleTrendChart extends StatelessWidget {
  const _SingleTrendChart({
    required this.series,
    required this.startDate,
    required this.l10n,
  });

  final ReviewTrendSeries series;
  final String startDate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final values = series.values;
    final typography = context.theme.typography;

    // Backend sends observed-only values: unknown days are omitted, while an
    // explicitly recorded zero remains. Empty state is therefore strictly
    // "no observed values"; a non-empty all-zero series is real data.
    if (values.isEmpty) {
      return _TrendEmptyState(l10n: l10n);
    }

    final resolvedColor = series.color.solid(context);
    final dayCount = values.length;

    final spots = values
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    // Use actual data range for Y axis with a small padding.
    final dataMin = values.reduce((a, b) => a < b ? a : b);
    final dataMax = values.reduce((a, b) => a > b ? a : b);
    final dataSpan = (dataMax - dataMin).abs() < 0.001
        ? dataMax.abs() < 0.001
              ? 1.0
              : dataMax
        : (dataMax - dataMin);
    final yPadding = dataSpan * 0.15;
    final minY = (dataMin - yPadding).clamp(0.0, double.infinity);
    final maxY = dataMax + yPadding;

    final labels = _generateDateLabels(dayCount, context);
    final labelInterval = dayCount <= 7 ? 1.0 : (dayCount / 6).ceilToDouble();

    // Coverage annotation from observedMetric.
    final om = series.observedMetric;
    final coverageLabel = om != null
        ? om.expectedCount != null
              ? l10n.reviewTrendCoverage(om.observedCount, om.expectedCount!)
              : l10n.reviewTrendCoveragePartial(om.observedCount)
        : null;

    return FCard(
      child: Container(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: context.theme.style.borderRadius.md,
          border: Border.all(color: SemanticColor.neutral.border(context)),
        ),
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current value row
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${series.currentValue}${series.unit}',
                  style: typography.display.xl.copyWith(
                    color: resolvedColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            SizedBox(
              height: ResponsiveSizing.scaleByHeight(
                context,
                fraction: 0.22,
                minValue: 144,
                maxValue: 200,
              ),
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (dayCount - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: SemanticColor.neutral.border(context),
                      strokeWidth: 0.5,
                    ),
                    horizontalInterval: dataSpan < 0.001 ? 1.0 : dataSpan / 4,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: labelInterval,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          if (labelInterval > 1 &&
                              index % labelInterval.round() != 0 &&
                              index != labels.length - 1) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: Spacing.sm),
                            child: Text(
                              labels[index],
                              style: typography.body.xs.copyWith(
                                color: SemanticColor.neutral.solid(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => colors.card,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final index = spot.spotIndex;
                          final value = index >= 0 && index < values.length
                              ? values[index]
                              : null;
                          final dateLabel = _dateLabelForIndex(index, context);
                          final valueText = value != null
                              ? '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}${series.unit}'
                              : series.currentValue;
                          return LineTooltipItem(
                            '$valueText\n$dateLabel',
                            typography.body.xs.copyWith(
                              color: resolvedColor,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      color: resolvedColor,
                      barWidth: 2,
                      dotData: FlDotData(
                        show: dayCount <= 10,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(radius: 3, color: resolvedColor),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: resolvedColor.withValues(alpha: 0.08),
                      ),
                      isCurved: dayCount > 10,
                      curveSmoothness: 0.3,
                    ),
                  ],
                ),
              ),
            ),
            // 覆盖率说明（X/N 天 + 数据窗口）与口径说明。
            if (om != null)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.md),
                child: _TrendFooter(
                  coverageLabel: coverageLabel ?? '',
                  windowStart: om.windowStart,
                  windowEnd: om.windowEnd,
                  l10n: l10n,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Generates locale-aware date labels starting from [startDate].
  List<String> _generateDateLabels(int count, BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final parsed = DateTime.tryParse(startDate);
    if (parsed == null) {
      return List.generate(count, (i) => '${i + 1}');
    }
    final formatter = DateFormat.Md(locale);
    return List.generate(count, (i) {
      final date = parsed.add(Duration(days: i));
      return formatter.format(date);
    });
  }

  /// Returns a locale-aware date label for a specific chart index.
  String _dateLabelForIndex(int index, BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final parsed = DateTime.tryParse(startDate);
    if (parsed == null || index < 0) return '';
    final date = parsed.add(Duration(days: index));
    return DateFormat.MMMEd(locale).format(date);
  }
}

// ---------------------------------------------------------------------------
// Trend footer: coverage (X/N 天) + data window + gap-note (口径说明)

class _TrendFooter extends StatelessWidget {
  const _TrendFooter({
    required this.coverageLabel,
    required this.windowStart,
    required this.windowEnd,
    required this.l10n,
  });

  final String coverageLabel;
  final String windowStart;
  final String windowEnd;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final muted = SemanticColor.neutral.solid(context);
    // 契约原文是 ISO 时间戳（`2026-09-28T00:00:00.000Z`），必须本地化后再上屏
    // （此前直接把 windowStart/windowEnd 拼进文案，真机显示原始 ISO 串）。
    final window = windowStart.isEmpty || windowEnd.isEmpty
        ? null
        : l10n.reviewNoteworthyWindow(
            reviewWindowDateLabel(context, windowStart),
            reviewWindowDateLabel(context, windowEnd),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 覆盖率与数据窗口都是变宽文本：用 Wrap 让放不下的那一项换行，而不是
        // 让尾部非 flex 的 Text 在 Row 里吃掉无界主轴约束后右溢出。覆盖率说明
        // 放开换行（内容不得截断）；窗口标注限单行 + 省略号，因为解析失败时会
        // 回显契约原文，长串不能在卡片里撑破或逐字折行。
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Spacing.md,
          runSpacing: Spacing.xs,
          children: [
            Text(
              coverageLabel,
              style: typography.body.xs.copyWith(color: muted),
            ),
            if (window != null)
              Text(
                window,
                style: typography.body.xs.copyWith(color: muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          l10n.reviewTrendGapNote,
          style: typography.body.xs.copyWith(color: muted),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared empty-state card

class _TrendEmptyState extends StatelessWidget {
  const _TrendEmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return FCard(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.xl4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SemanticIcons.reportChart,
                size: IconSizeTokens.xl2,
                color: SemanticColor.neutral.solid(context),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.reviewTrendEmptyTitle,
                style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.reviewTrendEmptyBody,
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers

/// Checks whether all trend series have no observed data.
///
/// "Empty" is strictly defined as `values.isEmpty` — since unknown days are
/// no longer zero-filled, a series with no observed data points has an
/// empty values list.
bool _allSeriesEmpty(List<ReviewTrendSeries> trends) {
  if (trends.isEmpty) return true;
  return trends.every((series) => series.values.isEmpty);
}
