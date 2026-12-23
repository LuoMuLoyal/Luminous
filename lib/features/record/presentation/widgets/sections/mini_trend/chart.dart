import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/labels.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Single-category mini line chart.
///
/// Only recorded days with a numeric value are plotted; contiguous runs are
/// drawn as separate lines so unrecorded days stay gaps instead of being
/// interpolated as zero. The y-axis uses a small set of round ticks (units
/// live in the header/mean copy) and axis labels stay at the readable xs size.
/// Touching a point shows its full date and value.
class MiniTrendChart extends StatelessWidget {
  const MiniTrendChart({
    super.key,
    required this.aggregate,
    required this.rangeLabel,
    required this.l10n,
  });

  final RecordTrendAggregate aggregate;
  final String rangeLabel;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final points = aggregate.points;
    final valued = <double>[
      for (final point in points)
        if (point.value != null) point.value!,
    ];
    if (valued.isEmpty) return const SizedBox(height: 144);

    final minValue = valued.reduce(math.min);
    final maxValue = valued.reduce(math.max);
    final axis = _niceAxis(minValue, maxValue);

    final runs = <List<int>>[];
    List<int>? currentRun;
    for (var index = 0; index < points.length; index++) {
      if (points[index].value != null) {
        currentRun ??= <int>[];
        currentRun.add(index);
      } else if (currentRun != null) {
        runs.add(currentRun);
        currentRun = null;
      }
    }
    if (currentRun != null) runs.add(currentRun);

    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final lineColor = SemanticColor.primary.solid(context);
    final areaColor = SemanticColor.primary.subtle(context);
    final gridColor = SemanticColor.neutral.border(context);
    final labelColor = SemanticColor.neutral.solid(context);
    final locale = Localizations.localeOf(context);
    final dateFormat = DateFormat.Md(locale.toString());
    final tooltipDateFormat = DateFormat.MMMd(locale.toString());
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    final labelLimit = points.length <= 7
        ? (largeText ? 4 : 7)
        : (largeText ? 4 : 5);
    final tickIndexes = _tickIndexes(points.length, labelLimit);
    final mean = aggregate.mean;
    final semanticsMean = mean == null
        ? '—'
        : recordTrendValueLabel(l10n, aggregate.kind, mean);
    final semanticsLabel = l10n.recordMiniTrendChartSemantics(
      recordTrendKindLabel(l10n, aggregate.kind),
      rangeLabel,
      aggregate.recordedDays,
      aggregate.totalDays,
      semanticsMean,
    );
    final axisTextStyle = TextStyle(
      fontSize: typography.body.xs.fontSize,
      color: labelColor,
    );

    final bars = <LineChartBarData>[
      for (final run in runs)
        LineChartBarData(
          spots: [
            for (final index in run)
              FlSpot(index.toDouble(), points[index].value!),
          ],
          color: lineColor,
          barWidth: 2.5,
          isStrokeCapRound: true,
          isStrokeJoinRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, bar, index) =>
                FlDotCirclePainter(radius: 3, color: lineColor, strokeWidth: 0),
          ),
          belowBarData: BarAreaData(show: true, color: areaColor),
        ),
    ];

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: SizedBox(
        height: 160,
        child: LineChart(
          LineChartData(
            minX: -0.5,
            maxX: points.length - 0.5,
            minY: axis.min,
            maxY: axis.max,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: axis.step,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: gridColor, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: axis.step,
                  minIncluded: true,
                  maxIncluded: true,
                  getTitlesWidget: (value, meta) {
                    if (value < axis.min - axis.step * 0.01 ||
                        value > axis.max + axis.step * 0.01) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(right: Spacing.sm),
                      child: Text(
                        recordTrendAxisLabel(value),
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        style: axisTextStyle,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (!tickIndexes.contains(index)) {
                      return const SizedBox.shrink();
                    }
                    final point = points[index];
                    return Padding(
                      padding: const EdgeInsets.only(top: Spacing.xs),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dateFormat.format(point.date),
                            maxLines: 1,
                            style: axisTextStyle,
                          ),
                          if (!point.recorded)
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              width: 6,
                              height: 2,
                              decoration: BoxDecoration(
                                color: SemanticColor.neutral.borderStrong(
                                  context,
                                ),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              enabled: true,
              touchSpotThreshold: 24,
              touchTooltipData: LineTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                tooltipPadding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm,
                  vertical: Spacing.xs,
                ),
                tooltipBorderRadius: BorderRadius.circular(8),
                tooltipBorder: BorderSide(
                  color: SemanticColor.neutral.border(context),
                ),
                getTooltipColor: (_) => colors.card,
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    if (_pointAt(points, spot.x) case final point?)
                      LineTooltipItem(
                        '${tooltipDateFormat.format(point.date)}\n'
                        '${recordTrendValueLabel(l10n, aggregate.kind, point.value ?? 0)}',
                        TextStyle(
                          fontSize: typography.body.xs.fontSize,
                          color: colors.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else
                      null,
                ],
              ),
            ),
            lineBarsData: bars,
          ),
        ),
      ),
    );
  }

  static RecordDailyPoint? _pointAt(List<RecordDailyPoint> points, double x) {
    final index = x.round();
    if (index < 0 || index >= points.length) return null;
    final point = points[index];
    return point.value == null ? null : point;
  }

  static Set<int> _tickIndexes(int length, int maxLabels) {
    if (length <= 0) return const <int>{};
    if (length <= maxLabels) {
      return {for (var i = 0; i < length; i++) i};
    }
    final count = math.min(maxLabels, length);
    final step = (length - 1) / (count - 1);
    final indexes = <int>{0, length - 1};
    for (var i = 1; i < count - 1; i++) {
      indexes.add((i * step).round());
    }
    return indexes;
  }

  /// Round y-axis bounds with two intervals so gridline labels stay on
  /// familiar steps (`1000 / 1500 / 2000`, `6 / 7 / 8`) instead of raw
  /// data-extreme decimals.
  static ({double min, double max, double step}) _niceAxis(
    double rawMin,
    double rawMax,
  ) {
    if (!rawMin.isFinite || !rawMax.isFinite) {
      return (min: 0, max: 1, step: 0.5);
    }
    var lower = rawMin;
    var upper = rawMax;
    if ((upper - lower).abs() < 1e-6) {
      final pad = math.max(upper.abs() * 0.1, 1.0);
      lower -= pad;
      upper += pad;
    } else {
      final pad = (upper - lower) * 0.12;
      lower -= pad;
      upper += pad;
    }
    lower = math.max(0.0, lower);
    final rawStep = (upper - lower) / 2;
    if (!rawStep.isFinite || rawStep <= 0) {
      return (min: 0, max: 1, step: 0.5);
    }
    final magnitude = math
        .pow(10, (math.log(rawStep) / math.ln10).floor())
        .toDouble();
    final normalized = rawStep / magnitude;
    final factor = normalized <= 1
        ? 1.0
        : normalized <= 2
        ? 2.0
        : normalized <= 2.5
        ? 2.5
        : normalized <= 5
        ? 5.0
        : 10.0;
    final step = factor * magnitude;
    return (
      min: (lower / step).floor() * step,
      max: (upper / step).ceil() * step,
      step: step,
    );
  }
}
