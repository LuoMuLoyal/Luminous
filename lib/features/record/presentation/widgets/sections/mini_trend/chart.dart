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
/// interpolated as zero. Touching a point shows its date and value.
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
    if (valued.isEmpty) return const SizedBox(height: 136);

    final minValue = valued.reduce(math.min);
    final maxValue = valued.reduce(math.max);
    final span = maxValue - minValue;
    final pad = span.abs() < 1e-6
        ? math.max(maxValue.abs() * 0.1, 1)
        : span * 0.18;
    final minY = math.max(0.0, minValue - pad);
    final maxY = maxValue + pad;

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
    final tickIndexes = _tickIndexes(points.length);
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

    final bars = <LineChartBarData>[
      for (final run in runs)
        LineChartBarData(
          spots: [
            for (final index in run)
              FlSpot(index.toDouble(), points[index].value!),
          ],
          color: lineColor,
          barWidth: 2,
          isStrokeCapRound: true,
          isStrokeJoinRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
              radius: 2.5,
              color: lineColor,
              strokeWidth: 0,
            ),
          ),
          belowBarData: BarAreaData(show: true, color: areaColor),
        ),
    ];

    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: 152,
        child: LineChart(
          LineChartData(
            minX: -0.5,
            maxX: points.length - 0.5,
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (maxY - minY) / 2,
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
                  reservedSize: 44,
                  minIncluded: true,
                  maxIncluded: true,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(right: Spacing.xs),
                    child: Text(
                      recordTrendValueLabel(l10n, aggregate.kind, value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: typography.body.xs2.fontSize,
                        color: labelColor,
                      ),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (!tickIndexes.contains(index)) {
                      return const SizedBox.shrink();
                    }
                    final point = points[index];
                    final recorded = point.recorded;
                    return Padding(
                      padding: const EdgeInsets.only(top: Spacing.xs),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dateFormat.format(point.date),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: typography.body.xs2.fontSize,
                              color: labelColor,
                            ),
                          ),
                          if (!recorded)
                            Container(
                              margin: const EdgeInsets.only(top: 1),
                              width: 4,
                              height: 1.5,
                              color: SemanticColor.neutral.borderStrong(
                                context,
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
                getTooltipColor: (_) => colors.background,
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    if (_pointAt(points, spot.x) case final point?)
                      LineTooltipItem(
                        '${dateFormat.format(point.date)}\n'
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

  static Set<int> _tickIndexes(int length) {
    if (length <= 7) return {for (var i = 0; i < length; i++) i};
    return {
      0,
      (length * 0.25).floor(),
      (length * 0.5).floor(),
      (length * 0.75).floor(),
      length - 1,
    };
  }
}
