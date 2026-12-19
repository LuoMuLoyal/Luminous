// Vendored from mandarnilange/health_tracker_reports (MIT License).
// Source: lib/presentation/widgets/vital_trend_chart.dart
// Commit: 146409e
// (https://github.com/mandarnilange/health_tracker_reports/commit/146409e)
// Copyright (c) 2025 Mandar Nilange
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: Material import switched to material_ui; static
// status/legend colors replaced with Luminous SemanticColor tokens; the chart
// now has a bounded, configurable height instead of relying on Expanded, and
// empty/mismatched data renders the empty state. fl_chart math is unchanged.
import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import '../lab/reports/vital_models.dart';

/// A chart widget that displays vital sign trends over time.
///
/// Uses fl_chart to visualize vital measurements with a line chart for trend
/// visualization, reference range lines, status-colored points, a dual-line
/// chart for blood pressure (systolic + diastolic), touch tooltips and optional
/// statistics (average, min/max, trend indicator).
class VitalTrendChart extends StatelessWidget {
  /// Creates a [VitalTrendChart] with the given parameters.
  const VitalTrendChart({
    super.key,
    required this.measurements,
    required this.vitalType,
    required this.dates,
    this.showStatistics = false,
    this.chartHeight = 240,
    this.systolicLabel = 'Systolic',
    this.diastolicLabel = 'Diastolic',
    this.emptyLabel = 'No data available',
  });

  /// The vital measurements to display.
  final List<VitalMeasurement> measurements;

  /// The type of vital being displayed.
  final VitalType vitalType;

  /// The dates corresponding to each measurement.
  final List<DateTime> dates;

  /// Whether to show statistics (average, min/max, trend).
  final bool showStatistics;

  /// Height of the chart plot area.
  final double chartHeight;

  final String systolicLabel;
  final String diastolicLabel;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (measurements.isEmpty || dates.length != measurements.length) {
      return _buildEmptyState(context);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: 'Vital trend chart for ${vitalType.displayName}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isBloodPressure) _buildLegend(context, colorScheme),
          SizedBox(
            height: chartHeight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LineChart(_buildLineChartData(context, colorScheme)),
            ),
          ),
          if (showStatistics) _buildStatistics(context, colorScheme),
        ],
      ),
    );
  }

  /// Builds the empty state widget when there's no data.
  Widget _buildEmptyState(BuildContext context) {
    final neutral = SemanticColor.neutral.solid(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.show_chart,
              size: 64,
              color: neutral.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              emptyLabel,
              style: context.theme.typography.body.sm.copyWith(
                fontSize: 16,
                color: neutral.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the legend for blood pressure dual lines.
  Widget _buildLegend(BuildContext context, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _LegendItem(
            color: SemanticColor.destructive.solid(context),
            label: systolicLabel,
          ),
          const SizedBox(width: 24),
          _LegendItem(
            color: SemanticColor.info.solid(context),
            label: diastolicLabel,
          ),
        ],
      ),
    );
  }

  /// Builds the statistics display (average, min/max, trend).
  Widget _buildStatistics(BuildContext context, ColorScheme colorScheme) {
    final values = measurements.map((m) => m.value).toList();
    final average = values.reduce((a, b) => a + b) / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    // Calculate trend (simple: compare first and last values).
    final trend = measurements.last.value - measurements.first.value;
    final isIncreasing = trend > 0;
    final trendIcon = isIncreasing ? Icons.arrow_upward : Icons.arrow_downward;
    final trendColor = isIncreasing
        ? SemanticColor.destructive.solid(context)
        : SemanticColor.success.solid(context);
    final neutral = SemanticColor.neutral.solid(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: 'Avg',
            value: average.toStringAsFixed(1),
            unit: measurements.first.unit,
            labelColor: neutral,
          ),
          _StatItem(
            label: 'Min',
            value: min.toStringAsFixed(1),
            unit: measurements.first.unit,
            labelColor: neutral,
          ),
          _StatItem(
            label: 'Max',
            value: max.toStringAsFixed(1),
            unit: measurements.first.unit,
            labelColor: neutral,
          ),
          Row(
            children: [
              Icon(trendIcon, color: trendColor, size: 20),
              const SizedBox(width: 4),
              Text(
                'Trend',
                style: TextStyle(
                  color: trendColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the line chart data configuration.
  LineChartData _buildLineChartData(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final gridLine = colorScheme.outline.withValues(alpha: 0.2);
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: _calculateInterval(),
        getDrawingHorizontalLine: (value) {
          return FlLine(color: gridLine, strokeWidth: 1);
        },
        getDrawingVerticalLine: (value) {
          return FlLine(color: gridLine, strokeWidth: 1);
        },
      ),
      titlesData: _buildTitlesData(colorScheme),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.3)),
      ),
      lineBarsData: _buildLineBarsData(context, colorScheme),
      extraLinesData: _buildExtraLinesData(context, colorScheme),
      lineTouchData: _buildTouchData(colorScheme),
      minX: dates.first.millisecondsSinceEpoch.toDouble(),
      maxX: dates.last.millisecondsSinceEpoch.toDouble(),
      minY: _calculateMinY(),
      maxY: _calculateMaxY(),
    );
  }

  /// Builds the titles configuration for axes.
  FlTitlesData _buildTitlesData(ColorScheme colorScheme) {
    final labelColor = colorScheme.onSurface.withValues(alpha: 0.6);
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          interval: _calculateXInterval(),
          getTitlesWidget: (value, meta) {
            final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
            final formattedDate = DateFormat('MM/dd').format(date);

            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                formattedDate,
                style: TextStyle(color: labelColor, fontSize: 10),
              ),
            );
          },
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 45,
          interval: _calculateInterval(),
          getTitlesWidget: (value, meta) {
            return Text(
              value.toInt().toString(),
              style: TextStyle(color: labelColor, fontSize: 10),
            );
          },
        ),
      ),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }

  /// Builds the line bars data (one or two lines).
  List<LineChartBarData> _buildLineBarsData(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    if (_isBloodPressure) {
      return [_buildSystolicLine(context), _buildDiastolicLine(context)];
    }

    return [_buildSingleLine(context, colorScheme)];
  }

  /// Builds a single line for non-BP vitals.
  LineChartBarData _buildSingleLine(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final spots = <FlSpot>[];
    for (var i = 0; i < measurements.length; i++) {
      spots.add(
        FlSpot(
          dates[i].millisecondsSinceEpoch.toDouble(),
          measurements[i].value,
        ),
      );
    }
    final primary = SemanticColor.primary.solid(context);

    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: primary,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final status = measurements[index].status;
          final color = _statusColor(context, status);

          return FlDotCirclePainter(
            radius: 6,
            color: color,
            strokeWidth: 2,
            strokeColor: colorScheme.surface,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: primary.withValues(alpha: 0.1),
      ),
    );
  }

  /// Builds the systolic line for blood pressure.
  LineChartBarData _buildSystolicLine(BuildContext context) {
    final spots = <FlSpot>[];
    final systolicMeasurements = <VitalMeasurement>[];

    for (var i = 0; i < measurements.length; i++) {
      if (measurements[i].type == VitalType.bloodPressureSystolic) {
        spots.add(
          FlSpot(
            dates[i].millisecondsSinceEpoch.toDouble(),
            measurements[i].value,
          ),
        );
        systolicMeasurements.add(measurements[i]);
      }
    }
    final surface = Theme.of(context).colorScheme.surface;

    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: SemanticColor.destructive.solid(context),
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final status = systolicMeasurements[index].status;
          final color = _statusColor(context, status);

          return FlDotCirclePainter(
            radius: 6,
            color: color,
            strokeWidth: 2,
            strokeColor: surface,
          );
        },
      ),
    );
  }

  /// Builds the diastolic line for blood pressure.
  LineChartBarData _buildDiastolicLine(BuildContext context) {
    final spots = <FlSpot>[];
    final diastolicMeasurements = <VitalMeasurement>[];

    for (var i = 0; i < measurements.length; i++) {
      if (measurements[i].type == VitalType.bloodPressureDiastolic) {
        spots.add(
          FlSpot(
            dates[i].millisecondsSinceEpoch.toDouble(),
            measurements[i].value,
          ),
        );
        diastolicMeasurements.add(measurements[i]);
      }
    }
    final surface = Theme.of(context).colorScheme.surface;

    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: SemanticColor.info.solid(context),
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final status = diastolicMeasurements[index].status;
          final color = _statusColor(context, status);

          return FlDotCirclePainter(
            radius: 6,
            color: color,
            strokeWidth: 2,
            strokeColor: surface,
          );
        },
      ),
    );
  }

  /// Builds extra lines for reference range and optional average.
  ExtraLinesData? _buildExtraLinesData(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final averageColor = SemanticColor.info
        .solid(context)
        .withValues(alpha: 0.6);
    final averageLabelStyle = TextStyle(
      color: SemanticColor.info.solid(context),
      fontSize: 10,
      fontWeight: FontWeight.bold,
    );
    final referenceRange = measurements.first.referenceRange;
    if (referenceRange == null) {
      // If showing statistics, add average line.
      if (showStatistics) {
        final values = measurements.map((m) => m.value).toList();
        final average = values.reduce((a, b) => a + b) / values.length;

        return ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: average,
              color: averageColor,
              strokeWidth: 2,
              dashArray: [5, 5],
              label: HorizontalLineLabel(
                show: true,
                labelResolver: (line) => 'Avg',
                style: averageLabelStyle,
              ),
            ),
          ],
        );
      }
      return null;
    }

    final rangeColor = SemanticColor.success
        .solid(context)
        .withValues(alpha: 0.35);
    final horizontalLines = <HorizontalLine>[
      HorizontalLine(
        y: referenceRange.min,
        color: rangeColor,
        strokeWidth: 1,
        dashArray: [3, 3],
      ),
      HorizontalLine(
        y: referenceRange.max,
        color: rangeColor,
        strokeWidth: 1,
        dashArray: [3, 3],
      ),
    ];

    // Add average line if showing statistics.
    if (showStatistics) {
      final values = measurements.map((m) => m.value).toList();
      final average = values.reduce((a, b) => a + b) / values.length;

      horizontalLines.add(
        HorizontalLine(
          y: average,
          color: averageColor,
          strokeWidth: 2,
          dashArray: [5, 5],
          label: HorizontalLineLabel(
            show: true,
            labelResolver: (line) => 'Avg',
            style: averageLabelStyle,
          ),
        ),
      );
    }

    return ExtraLinesData(horizontalLines: horizontalLines);
  }

  /// Builds touch interaction configuration.
  LineTouchData _buildTouchData(ColorScheme colorScheme) {
    return LineTouchData(
      enabled: true,
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => colorScheme.inverseSurface,
        tooltipBorder: BorderSide(color: colorScheme.outline, width: 1),
        getTooltipItems: (touchedSpots) {
          return touchedSpots.map((touchedSpot) {
            final timestamp = touchedSpot.x;
            final date = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt());
            final formattedDate = DateFormat('MMM dd, yyyy').format(date);
            final value = touchedSpot.y;

            final unit = _isBloodPressure ? 'mmHg' : measurements.first.unit;
            final valueStr =
                '${value.toStringAsFixed(_isBloodPressure ? 0 : 1)} $unit';

            return LineTooltipItem(
              '$valueStr\n$formattedDate',
              TextStyle(
                color: colorScheme.onInverseSurface,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          }).toList();
        },
      ),
    );
  }

  /// Gets the color for a given status.
  Color _statusColor(BuildContext context, VitalStatus status) {
    switch (status) {
      case VitalStatus.normal:
        return SemanticColor.success.solid(context);
      case VitalStatus.warning:
        return SemanticColor.warning.solid(context);
      case VitalStatus.critical:
        return SemanticColor.destructive.solid(context);
    }
  }

  /// Calculates the minimum Y value for the chart.
  double _calculateMinY() {
    final values = measurements.map((m) => m.value).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final referenceRange = measurements.first.referenceRange;

    if (referenceRange != null) {
      return (minValue < referenceRange.min ? minValue : referenceRange.min) *
          0.9;
    }

    return minValue * 0.9;
  }

  /// Calculates the maximum Y value for the chart.
  double _calculateMaxY() {
    final values = measurements.map((m) => m.value).toList();
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final referenceRange = measurements.first.referenceRange;

    if (referenceRange != null) {
      return (maxValue > referenceRange.max ? maxValue : referenceRange.max) *
          1.1;
    }

    return maxValue * 1.1;
  }

  /// Calculates the Y-axis interval.
  double _calculateInterval() {
    final range = _calculateMaxY() - _calculateMinY();
    final interval = (range / 5).ceilToDouble();
    return interval <= 0 ? 1 : interval;
  }

  /// Calculates the X-axis interval for date labels.
  double _calculateXInterval() {
    if (dates.length < 2) {
      return const Duration(days: 1).inMilliseconds.toDouble();
    }
    final duration = dates.last.difference(dates.first);

    if (duration.inDays <= 7) {
      return const Duration(days: 1).inMilliseconds.toDouble();
    } else if (duration.inDays <= 14) {
      return const Duration(days: 2).inMilliseconds.toDouble();
    } else if (duration.inDays <= 30) {
      return const Duration(days: 5).inMilliseconds.toDouble();
    } else {
      return const Duration(days: 7).inMilliseconds.toDouble();
    }
  }

  /// Whether this is a blood pressure vital.
  bool get _isBloodPressure =>
      vitalType == VitalType.bloodPressureSystolic ||
      vitalType == VitalType.bloodPressureDiastolic;
}

/// A legend item for the chart.
class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

/// A statistics item display.
class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.labelColor,
  });

  final String label;
  final String value;
  final String unit;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: labelColor)),
        const SizedBox(height: 4),
        Text(
          '$value $unit',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
