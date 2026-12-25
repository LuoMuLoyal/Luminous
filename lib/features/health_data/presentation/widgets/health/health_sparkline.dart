// Vendored from Protocentral/healthypi_move_flutter (MIT License).
// Sources: lib/ui/charts/hpi_sparkline.dart, lib/ui/charts/hpi_spark_bars.dart
// Commit: 9871339d66988cb7faa188958259279f8d280fe0
// (https://github.com/Protocentral/healthypi_move_flutter/commit/9871339d66988cb7faa188958259279f8d280fe0)
// Copyright (c) 2024-2026 ProtoCentral
// License: MIT — full notice at
// https://github.com/Protocentral/healthypi_move_flutter/blob/9871339d66988cb7faa188958259279f8d280fe0/LICENSE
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
// Adapted for Luminous: Material import switched to material_ui; the two
// standalone spark painters are consolidated into one file. No logic changes.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A compact line sparkline with an optional soft area fill.
///
/// Fills its constraints, so the same widget serves a tiny metric-row spark
/// and a wide hero card. Values are plotted in order and the y-range auto-fits
/// with padding. Renders blank for fewer than two points, so a no-data metric
/// shows an empty area rather than a fabricated line.
class HealthSparkline extends StatelessWidget {
  const HealthSparkline({
    super.key,
    required this.values,
    required this.color,
    this.strokeWidth = 2,
    this.areaOpacity = 0.12,
    this.min,
    this.max,
    this.positions,
  });

  final List<double> values;
  final Color color;
  final double strokeWidth;

  /// Area fill alpha under the line; 0 disables the fill.
  final double areaOpacity;

  /// Optional fixed y-bounds; when null the range auto-fits to the data.
  final double? min;
  final double? max;

  /// Optional real horizontal positions normalized to `[0, 1]`, one per value.
  ///
  /// Without them the points are spread evenly. Supply positions wherever the
  /// spark sits under a fixed time axis (for example a rolling 24-hour window
  /// with empty hours omitted) so gaps stay visible.
  final List<double>? positions;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _HealthSparklinePainter(
          values: values,
          color: color,
          strokeWidth: strokeWidth,
          areaOpacity: areaOpacity,
          fixedMin: min,
          fixedMax: max,
          positions: positions,
        ),
      ),
    );
  }
}

class _HealthSparklinePainter extends CustomPainter {
  _HealthSparklinePainter({
    required this.values,
    required this.color,
    required this.strokeWidth,
    required this.areaOpacity,
    this.fixedMin,
    this.fixedMax,
    this.positions,
  });

  final List<double> values;
  final Color color;
  final double strokeWidth;
  final double areaOpacity;
  final double? fixedMin;
  final double? fixedMax;
  final List<double>? positions;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    var lo = fixedMin ?? values.reduce((a, b) => a < b ? a : b);
    var hi = fixedMax ?? values.reduce((a, b) => a > b ? a : b);
    if (hi - lo < 1e-6) {
      // Flat series — center it so the line doesn't clip to an edge.
      lo -= 1;
      hi += 1;
    }
    const padY = 3.0;
    final plotH = size.height - padY * 2;
    final pos = positions;
    double x(int i) => (pos != null && i < pos.length)
        ? size.width * pos[i]
        : size.width * i / (values.length - 1);
    double y(double v) => padY + plotH * (1 - (v - lo) / (hi - lo));

    final path = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }

    if (areaOpacity > 0) {
      // Close under the drawn span, not under the whole card — with real
      // positions the line need not reach either edge.
      final fill = Path.from(path)
        ..lineTo(x(values.length - 1), size.height)
        ..lineTo(x(0), size.height)
        ..close();
      canvas.drawPath(
        fill,
        Paint()..color = color.withValues(alpha: areaOpacity),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HealthSparklinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.areaOpacity != areaOpacity ||
      oldDelegate.fixedMin != fixedMin ||
      oldDelegate.fixedMax != fixedMax ||
      oldDelegate.positions != positions;
}

/// A compact hourly/daily bar mini-chart for metric rows and tiles.
///
/// Rounded-cap vertical bars fill the available constraints and are normalized
/// to the max value. Blank for an empty or all-zero series (no fabricated
/// bars).
class HealthSparkBars extends StatelessWidget {
  const HealthSparkBars({
    super.key,
    required this.values,
    required this.color,
    this.barWidth = 2.4,
    this.gap = 1.6,
  });

  final List<double> values;
  final Color color;
  final double barWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _HealthSparkBarsPainter(
          values: values,
          color: color,
          barWidth: barWidth,
          gap: gap,
        ),
      ),
    );
  }
}

class _HealthSparkBarsPainter extends CustomPainter {
  _HealthSparkBarsPainter({
    required this.values,
    required this.color,
    required this.barWidth,
    required this.gap,
  });

  final List<double> values;
  final Color color;
  final double barWidth;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxV = values.reduce((a, b) => a > b ? a : b);
    if (maxV <= 0) return;

    // Fit bars to the available width, shrinking the stroke if needed.
    final n = values.length;
    var w = barWidth;
    var step = w + gap;
    if (step * n > size.width) {
      step = size.width / n;
      w = (step - gap).clamp(0.6, barWidth).toDouble();
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final startX = (size.width - step * n + gap) / 2 + w / 2;
    const minBar = 2.0;
    for (var i = 0; i < n; i++) {
      final h = math.min(
        size.height,
        minBar + (size.height - minBar) * (values[i] / maxV),
      );
      final x = startX + i * step;
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HealthSparkBarsPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.barWidth != barWidth ||
      oldDelegate.gap != gap;
}
