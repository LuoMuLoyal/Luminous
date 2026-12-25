// Vendored from Protocentral/healthypi_move_flutter (MIT License).
// Source: lib/ui/charts/hpi_trend_charts.dart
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
// Adapted for Luminous: Material import switched to material_ui; class names
// prefixed with Health; ProtoCentral HpiColors tokens replaced with theme colors
// (outlineVariant / onSurfaceVariant / error) and the bundled JetBrains Mono
// font family dropped. Painters, axis math and empty-data behavior unchanged.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Trend-detail charts: all width-parameterized CustomPainters that fill their
/// constraints, so the same painter serves a narrow phone plot and a wider
/// tablet pane. Shared conventions: a small plot inset, up to three hairline
/// gridlines with right-side value labels, and metric-colored marks. All render
/// blank for empty input — a no-data metric shows an empty card, never a
/// fabricated chart.

/// One hourly/daily bin for the candlestick: a min–max range with a center
/// mark.
class HealthTrendBin {
  const HealthTrendBin({
    required this.min,
    required this.max,
    required this.center,
  });

  final double min;
  final double max;
  final double center;
}

/// A shaded horizontal band (for example a 30-day resting HR baseline).
class HealthTrendBand {
  const HealthTrendBand({
    required this.lo,
    required this.hi,
    required this.color,
  });

  final double lo;
  final double hi;
  final Color color;
}

/// Where a series sits horizontally, when even index spacing would lie.
///
/// By default every painter here spreads its marks evenly across the plot:
/// mark `i` of `n` sits at `(i + 0.5) / n`. That is right for Week / Month /
/// 6M ranges whose axis ticks are read back off the data itself.
///
/// It is wrong wherever the axis is a fixed domain the data only partly fills
/// (for example a day of 24 hourly buckets). Pass a [HealthTrendXAxis] there so
/// each mark lands where it actually happened, leaving empty stretches empty.
///
/// [positions] are normalized to `[0, 1]` over the plot area, one per data
/// point, in the same order as the values. [slots] is how many cells the domain
/// has and sets the mark width, which comes from the domain rather than from
/// the sample count — otherwise two readings would draw as two half-plot-wide
/// slabs.
class HealthTrendXAxis {
  const HealthTrendXAxis({required this.positions, required this.slots});

  /// A day of local-hour buckets across 24 slots.
  ///
  /// Each mark takes its hour's centre, because a bucket stamped `t` stands for
  /// `[t, t+1h)`. Hours are read in local time.
  factory HealthTrendXAxis.localHours(Iterable<DateTime> at) =>
      HealthTrendXAxis(
        positions: [for (final t in at) (t.hour + 0.5) / 24],
        slots: 24,
      );

  final List<double> positions;
  final int slots;

  /// Normalized position of mark [i], falling back to even index spacing when
  /// the caller supplied fewer positions than values.
  double at(int i, int n) =>
      i < positions.length ? positions[i] : (i + 0.5) / n;
}

/// Width reserved at the right of every painter here for its y-axis labels.
///
/// Public so an x-axis drawn *beneath* a chart can inset by the same amount and
/// line its ticks up with the marks instead of with the card edge.
const double kHealthTrendRightGutter = 30;

const double _rightGutter = kHealthTrendRightGutter;
const double _padY = 8;

({double lo, double hi}) _fit(double lo, double hi) {
  if (hi - lo < 1e-6) return (lo: lo - 1, hi: hi + 1);
  final pad = (hi - lo) * 0.12;
  return (lo: lo - pad, hi: hi + pad);
}

void _drawGrid(
  Canvas canvas,
  Size size,
  double plotW,
  double lo,
  double hi, {
  required Color gridColor,
  required Color labelColor,
  String Function(double)? label,
}) {
  final labelPainter = TextPainter(textDirection: TextDirection.ltr);
  final line = Paint()
    ..color = gridColor
    ..strokeWidth = 1;
  for (var i = 0; i <= 2; i++) {
    final v = lo + (hi - lo) * i / 2;
    final y = _padY + (size.height - 2 * _padY) * (1 - i / 2);
    canvas.drawLine(Offset(0, y), Offset(plotW, y), line);
    if (label != null) {
      labelPainter.text = TextSpan(
        text: label(v),
        style: TextStyle(color: labelColor, fontSize: 9),
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(plotW + 6, y - labelPainter.height / 2),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Candlestick — hourly/daily min–max as rounded vertical strokes (HR, generic).
// ---------------------------------------------------------------------------

class HealthCandleChart extends StatelessWidget {
  const HealthCandleChart({
    super.key,
    required this.bins,
    required this.color,
    this.band,
    this.yLabel,
    this.xAxis,
  });

  final List<HealthTrendBin> bins;
  final Color color;
  final HealthTrendBand? band;
  final String Function(double)? yLabel;

  /// Real horizontal positions; null spreads the bins evenly.
  final HealthTrendXAxis? xAxis;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _CandlePainter(
          bins,
          color,
          band,
          yLabel,
          xAxis,
          scheme.outlineVariant.withValues(alpha: 0.6),
          scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter(
    this.bins,
    this.color,
    this.band,
    this.yLabel,
    this.xAxis,
    this.gridColor,
    this.labelColor,
  );

  final List<HealthTrendBin> bins;
  final Color color;
  final HealthTrendBand? band;
  final String Function(double)? yLabel;
  final HealthTrendXAxis? xAxis;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (bins.isEmpty) return;
    final plotW = size.width - _rightGutter;
    if (plotW <= 0) return;
    var lo = bins.map((b) => b.min).reduce(math.min);
    var hi = bins.map((b) => b.max).reduce(math.max);
    final bandValue = band;
    if (bandValue != null) {
      lo = math.min(lo, bandValue.lo);
      hi = math.max(hi, bandValue.hi);
    }
    final r = _fit(lo, hi);
    lo = r.lo;
    hi = r.hi;
    double y(double v) =>
        _padY + (size.height - 2 * _padY) * (1 - (v - lo) / (hi - lo));

    if (bandValue != null) {
      final rect = Rect.fromLTRB(0, y(bandValue.hi), plotW, y(bandValue.lo));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = bandValue.color,
      );
    }
    _drawGrid(
      canvas,
      size,
      plotW,
      lo,
      hi,
      gridColor: gridColor,
      labelColor: labelColor,
      label: yLabel,
    );

    final n = bins.length;
    // Width comes from the axis domain, not the sample count: on a 24-hour day
    // two readings are two thin marks, not two half-plot slabs.
    final stroke = (plotW / (xAxis?.slots ?? n) * 0.5)
        .clamp(3.0, 9.0)
        .toDouble();
    final paint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      final x = plotW * (xAxis?.at(i, n) ?? (i + 0.5) / n);
      canvas.drawLine(
        Offset(x, y(bins[i].max)),
        Offset(x, y(bins[i].min)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CandlePainter oldDelegate) =>
      oldDelegate.bins != bins ||
      oldDelegate.color != color ||
      oldDelegate.xAxis != xAxis ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelColor != labelColor;
}

// ---------------------------------------------------------------------------
// Bars — hourly/daily totals with an optional dashed goal line (steps).
// ---------------------------------------------------------------------------

class HealthTrendBarChart extends StatelessWidget {
  const HealthTrendBarChart({
    super.key,
    required this.values,
    required this.color,
    this.goal,
    this.goalLabel,
    this.xAxis,
  });

  final List<double> values;
  final Color color;
  final double? goal;
  final String? goalLabel;

  /// Real horizontal positions; null spreads the bars evenly.
  final HealthTrendXAxis? xAxis;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _TrendBarPainter(values, color, goal, goalLabel, xAxis),
      ),
    );
  }
}

class _TrendBarPainter extends CustomPainter {
  _TrendBarPainter(
    this.values,
    this.color,
    this.goal,
    this.goalLabel,
    this.xAxis,
  );

  final List<double> values;
  final Color color;
  final double? goal;
  final String? goalLabel;
  final HealthTrendXAxis? xAxis;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final plotW = size.width - _rightGutter;
    if (plotW <= 0) return;
    var hi = values.reduce(math.max);
    if (goal != null) hi = math.max(hi, goal!);
    if (hi <= 0) return;
    hi *= 1.1;
    double y(double v) => _padY + (size.height - 2 * _padY) * (1 - v / hi);

    final n = values.length;
    // The bar width belongs to the domain, not the sample count.
    final stroke = (plotW / (xAxis?.slots ?? n) * 0.55)
        .clamp(3.0, 22.0)
        .toDouble();
    final paint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final base = size.height - _padY;
    for (var i = 0; i < n; i++) {
      if (values[i] <= 0) continue;
      final x = plotW * (xAxis?.at(i, n) ?? (i + 0.5) / n);
      canvas.drawLine(Offset(x, base), Offset(x, y(values[i])), paint);
    }

    if (goal != null) {
      final gy = y(goal!);
      final dash = Paint()
        ..color = color.withValues(alpha: 0.6)
        ..strokeWidth = 1.2;
      for (double x = 0; x < plotW; x += 7) {
        canvas.drawLine(Offset(x, gy), Offset(x + 3, gy), dash);
      }
      if (goalLabel != null) {
        final tp = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: goalLabel,
            style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 9),
          ),
        )..layout();
        tp.paint(canvas, Offset(plotW + 4, gy - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_TrendBarPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.xAxis != xAxis;
}

// ---------------------------------------------------------------------------
// Line — a curve with gridlines, an optional baseline and event dots
// (SpO₂ night curve with sub-95 dips; temp nightly line).
// ---------------------------------------------------------------------------

class HealthLineChart extends StatelessWidget {
  const HealthLineChart({
    super.key,
    required this.values,
    required this.color,
    this.baseline,
    this.eventIndices = const [],
    this.eventColor,
    this.yLabel,
    this.yRange,
    this.xAxis,
  });

  final List<double> values;
  final Color color;
  final double? baseline;
  final List<int> eventIndices;
  final Color? eventColor;
  final String Function(double)? yLabel;
  final (double, double)? yRange;

  /// Real horizontal positions; null spreads the points evenly.
  final HealthTrendXAxis? xAxis;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _LinePainter(
          values,
          color,
          baseline,
          eventIndices,
          eventColor ?? scheme.error,
          yLabel,
          yRange,
          xAxis,
          scheme.outlineVariant.withValues(alpha: 0.6),
          scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(
    this.values,
    this.color,
    this.baseline,
    this.events,
    this.eventColor,
    this.yLabel,
    this.yRange,
    this.xAxis,
    this.gridColor,
    this.labelColor,
  );

  final List<double> values;
  final Color color;
  final double? baseline;
  final List<int> events;
  final Color eventColor;
  final String Function(double)? yLabel;
  final (double, double)? yRange;
  final HealthTrendXAxis? xAxis;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final plotW = size.width - _rightGutter;
    if (plotW <= 0) return;
    double lo;
    double hi;
    if (yRange case (final low, final high)?) {
      lo = low;
      hi = high;
    } else {
      final r = _fit(values.reduce(math.min), values.reduce(math.max));
      lo = r.lo;
      hi = r.hi;
    }

    // A single reading draws the grid and marks the point instead of painting
    // nothing (which would read as a broken card).
    if (values.length < 2) {
      _drawGrid(
        canvas,
        size,
        plotW,
        lo,
        hi,
        gridColor: gridColor,
        labelColor: labelColor,
        label: yLabel,
      );
      final only = values.first;
      if (only >= lo && only <= hi) {
        final cy =
            _padY + (size.height - 2 * _padY) * (1 - (only - lo) / (hi - lo));
        final ax = xAxis;
        final cx = (ax != null && ax.positions.isNotEmpty)
            ? plotW * ax.positions.first
            : plotW / 2;
        canvas.drawCircle(Offset(cx, cy), 3.5, Paint()..color = color);
      }
      return;
    }

    double x(int i) {
      final ax = xAxis;
      if (ax != null && i < ax.positions.length) return plotW * ax.positions[i];
      return plotW * i / (values.length - 1);
    }

    double y(double v) =>
        _padY + (size.height - 2 * _padY) * (1 - (v - lo) / (hi - lo));

    _drawGrid(
      canvas,
      size,
      plotW,
      lo,
      hi,
      gridColor: gridColor,
      labelColor: labelColor,
      label: yLabel,
    );

    if (baseline != null) {
      final by = y(baseline!);
      final dash = Paint()
        ..color = color.withValues(alpha: 0.5)
        ..strokeWidth = 1;
      for (double px = 0; px < plotW; px += 8) {
        canvas.drawLine(Offset(px, by), Offset(px + 4, by), dash);
      }
    }

    final path = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    // Close the area under the drawn span, not under the whole card.
    final fill = Path.from(path)
      ..lineTo(x(values.length - 1), size.height)
      ..lineTo(x(0), size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    for (final i in events) {
      if (i < 0 || i >= values.length) continue;
      canvas.drawCircle(
        Offset(x(i), y(values[i])),
        3.5,
        Paint()..color = eventColor,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.xAxis != xAxis ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelColor != labelColor;
}

// ---------------------------------------------------------------------------
// Lollipops — daily deviation above/below a baseline midline (temp, HR-vs-base).
// Positive lobes use [aboveColor], negative use [belowColor].
// ---------------------------------------------------------------------------

class HealthLollipopChart extends StatelessWidget {
  const HealthLollipopChart({
    super.key,
    required this.deviations,
    required this.aboveColor,
    required this.belowColor,
  });

  final List<double> deviations; // signed, around 0
  final Color aboveColor;
  final Color belowColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _LollipopPainter(
          deviations,
          aboveColor,
          belowColor,
          scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

class _LollipopPainter extends CustomPainter {
  _LollipopPainter(this.dev, this.above, this.below, this.midLineColor);

  final List<double> dev;
  final Color above;
  final Color below;
  final Color midLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (dev.isEmpty) return;
    final maxAbs = dev.map((d) => d.abs()).reduce(math.max);
    final span = maxAbs < 1e-6 ? 1.0 : maxAbs * 1.2;
    final mid = size.height / 2;
    final half = size.height / 2 - _padY;

    final dash = Paint()
      ..color = midLineColor
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, mid), Offset(x + 4, mid), dash);
    }

    final n = dev.length;
    final stroke = (size.width / n * 0.45).clamp(4.0, 10.0).toDouble();
    for (var i = 0; i < n; i++) {
      final x = size.width * (i + 0.5) / n;
      final len = half * (dev[i].abs() / span);
      final up = dev[i] >= 0;
      final paint = Paint()
        ..color = up ? above : below
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x, mid),
        Offset(x, up ? mid - len : mid + len),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LollipopPainter oldDelegate) =>
      oldDelegate.dev != dev ||
      oldDelegate.above != above ||
      oldDelegate.below != below ||
      oldDelegate.midLineColor != midLineColor;
}
