import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/presentation/utils/review_formatters.dart';
import 'package:luminous/features/review/presentation/widgets/shared/section_models.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// 多维度趋势：把多个 [ReviewTrendSeries] 叠在同一张折线图上。
///
/// 与 `ReviewTrendSection`（单维、卡片内 tab 切换）互补：
/// - 单维回答「这一个指标最近怎么走」；
/// - 多维回答「几个指标之间是不是同向变化」——这是需求原文第 5 条
///   「单维度、多维度组件都做」里的后者。
///
/// 各维度单位不同（饮水 ml、睡眠小时、用药百分比），所以**不做同一个 Y 轴**：
/// 每条线各自归一化到自己的 min–max，Y 轴不显示刻度，只保留网格。
/// 图例给出每个维度的当前值，用户据此读绝对值。
///
/// 归一化的代价是「线的绝对高度不代表跨维度的大小」，所以图例必须给出当前值，
/// 底部只用一句话指向图例（HIG：说明性长句不进 UI，能靠布局表达就不写）。
class ReviewMultiTrendSection extends StatelessWidget {
  const ReviewMultiTrendSection({
    super.key,
    required this.trends,
    required this.startDate,
    this.kinds,
  });

  /// 全部可用维度；[kinds] 为空时取有数据的全部维度。
  final List<ReviewTrendSeries> trends;

  /// 数据窗口起始日（ISO），用于 X 轴日期标签。
  final String startDate;

  /// 只展示这些维度；空表示全部。
  final List<ReviewDataKind>? kinds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = _selectedSeries();

    if (selected.isEmpty) {
      return _EmptyMultiTrend(l10n: l10n);
    }

    final geometries = [
      for (final series in selected)
        _MultiGeometry.forSeries(series, startDate),
    ];
    final dayCount = geometries
        .map((geometry) => geometry.dayCount)
        .fold(0, (a, b) => a > b ? a : b);
    final labels = _axisLabels(context, geometries, dayCount);
    final typography = context.theme.typography;
    final colors = context.theme.colors;

    final lineBars = <LineChartBarData>[];
    final barSeriesIndex = <int>[];
    for (var seriesIndex = 0; seriesIndex < selected.length; seriesIndex++) {
      final series = selected[seriesIndex];
      final geometry = geometries[seriesIndex];
      final minValue = series.values.reduce((a, b) => a < b ? a : b);
      final maxValue = series.values.reduce((a, b) => a > b ? a : b);
      final span = maxValue - minValue;
      for (final run in geometry.runs) {
        final spots = [
          for (final index in run)
            FlSpot(
              geometry.points[index].index.toDouble(),
              span.abs() < 0.0001
                  ? 0.5
                  : (geometry.points[index].value! - minValue) / span,
            ),
        ];
        lineBars.add(
          LineChartBarData(
            spots: spots,
            color: series.color.solid(context),
            barWidth: 2,
            dotData: FlDotData(show: dayCount <= 7 || spots.length == 1),
            belowBarData: BarAreaData(show: false),
            isCurved: spots.length > 2 && dayCount > 10,
            curveSmoothness: 0.3,
          ),
        );
        barSeriesIndex.add(seriesIndex);
      }
    }

    return Container(
      key: const Key('review-multi-trend-section'),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: context.theme.style.borderRadius.md,
        border: Border.all(color: SemanticColor.neutral.border(context)),
      ),
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.reviewMultiTrendTitle,
            style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.reviewMultiTrendSubtitle,
            style: typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
          const SizedBox(height: Spacing.md),
          _Legend(series: selected, l10n: l10n),
          const SizedBox(height: Spacing.md),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (dayCount - 1).clamp(0, double.infinity).toDouble(),
                minY: 0,
                maxY: 1,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: SemanticColor.neutral.border(context),
                    strokeWidth: 0.5,
                  ),
                  horizontalInterval: 0.25,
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
                  // Y 轴是归一化的相对位置，刻度没有意义。
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: _labelInterval(dayCount),
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= labels.length) {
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
                        final seriesIndex = barSeriesIndex[spot.barIndex];
                        final series = selected[seriesIndex];
                        final geometry = geometries[seriesIndex];
                        final index = spot.x.round();
                        final point =
                            index >= 0 && index < geometry.points.length
                            ? geometry.points[index]
                            : null;
                        final raw = point?.value;
                        final valueText = raw == null
                            ? l10n.reviewTrendMissingValue
                            : '${reviewTrendValueLabel(raw)}${series.unit}';
                        final dateLabel = point == null
                            ? ''
                            : _tooltipDate(context, point, startDate);
                        return LineTooltipItem(
                          '${reviewMetricTitle(l10n, series.kind)} '
                          '$valueText\n$dateLabel',
                          typography.body.xs.copyWith(
                            color: series.color.solid(context),
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: lineBars,
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.reviewMultiTrendNormalizedNote,
            style: typography.body.xs.copyWith(
              color: SemanticColor.neutral.solid(context),
            ),
          ),
        ],
      ),
    );
  }

  List<ReviewTrendSeries> _selectedSeries() {
    final wanted = kinds;
    final withData = trends.where((series) => series.values.isNotEmpty);
    if (wanted == null || wanted.isEmpty) return withData.toList();
    return withData.where((series) => wanted.contains(series.kind)).toList();
  }

  List<String> _axisLabels(
    BuildContext context,
    List<_MultiGeometry> geometries,
    int dayCount,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat.Md(locale);
    final start = _parseDate(startDate);
    return List.generate(dayCount, (index) {
      for (final geometry in geometries) {
        if (index < geometry.points.length) {
          final parsed = _parseDate(geometry.points[index].date);
          if (parsed != null) return formatter.format(parsed);
        }
      }
      final date = start?.add(Duration(days: index));
      return date == null ? '${index + 1}' : formatter.format(date);
    });
  }

  String _tooltipDate(
    BuildContext context,
    _MultiPoint point,
    String startDate,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final date =
        _parseDate(point.date) ??
        _parseDate(startDate)?.add(Duration(days: point.index));
    if (date == null) return '';
    return DateFormat.MMMEd(locale).format(date);
  }

  double _labelInterval(int dayCount) {
    if (dayCount <= 7) return 1;
    if (dayCount <= 14) return 2;
    return (dayCount / 6).ceilToDouble();
  }
}

class _MultiPoint {
  const _MultiPoint({
    required this.index,
    required this.date,
    required this.value,
  });

  final int index;
  final String date;
  final double? value;

  bool get hasValue => value != null;
}

class _MultiGeometry {
  const _MultiGeometry({
    required this.points,
    required this.runs,
    required this.dayCount,
  });

  factory _MultiGeometry.forSeries(ReviewTrendSeries series, String startDate) {
    final points = <_MultiPoint>[];
    var valueIndex = 0;
    final presence = series.presence;
    if (presence.isNotEmpty) {
      for (var index = 0; index < presence.length; index++) {
        final day = presence[index];
        double? value;
        if (day.recorded && valueIndex < series.values.length) {
          value = series.values[valueIndex].toDouble();
          valueIndex++;
        }
        points.add(_MultiPoint(index: index, date: day.date, value: value));
      }
    }
    if (presence.isEmpty) {
      for (var index = 0; index < series.values.length; index++) {
        points.add(
          _MultiPoint(
            index: index,
            date: _shiftedDate(startDate, index),
            value: series.values[index].toDouble(),
          ),
        );
      }
    } else {
      while (valueIndex < series.values.length) {
        final index = points.length;
        points.add(
          _MultiPoint(
            index: index,
            date: _shiftedDate(startDate, index),
            value: series.values[valueIndex].toDouble(),
          ),
        );
        valueIndex++;
      }
    }

    final runs = <List<int>>[];
    List<int>? current;
    for (var index = 0; index < points.length; index++) {
      if (points[index].hasValue) {
        current ??= <int>[];
        current.add(index);
      } else if (current != null) {
        runs.add(current);
        current = null;
      }
    }
    if (current != null) runs.add(current);

    return _MultiGeometry(points: points, runs: runs, dayCount: points.length);
  }

  final List<_MultiPoint> points;
  final List<List<int>> runs;
  final int dayCount;
}

DateTime? _parseDate(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(value.trim());
  if (match == null) return null;
  final year = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  final day = int.tryParse(match.group(3)!);
  if (year == null || month == null || day == null) return null;
  final parsed = DateTime(year, month, day);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return null;
  }
  return parsed;
}

String _shiftedDate(String startDate, int offset) {
  final start = _parseDate(startDate);
  if (start == null) return '';
  final date = start.add(Duration(days: offset));
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// 图例：色点 + 维度名 + 当前值。
///
/// 归一化之后线的绝对高度不可读，绝对值必须在这里给出。
class _Legend extends StatelessWidget {
  const _Legend({required this.series, required this.l10n});

  final List<ReviewTrendSeries> series;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.sm,
      children: [
        for (final item in series)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: item.color.solid(context),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: Spacing.xs),
              Text(
                '${reviewMetricTitle(l10n, item.kind)} '
                '${item.currentValue}${item.unit}',
                style: typography.body.xs,
              ),
            ],
          ),
      ],
    );
  }
}

class _EmptyMultiTrend extends StatelessWidget {
  const _EmptyMultiTrend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return FCard(
      key: const Key('review-multi-trend-empty'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reviewTrendEmptyTitle,
              style: context.theme.typography.body.md,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l10n.reviewTrendEmptyBody,
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
