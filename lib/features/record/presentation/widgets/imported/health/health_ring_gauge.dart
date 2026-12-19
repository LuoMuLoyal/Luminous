// Vendored from Protocentral/healthypi_move_flutter (MIT License).
// Source: lib/ui/charts/hpi_ring_gauge.dart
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
// Adapted for Luminous: Material import switched to material_ui; fixed
// ProtoCentral dark-theme tokens replaced with optional trackColor parameters
// resolved from the Material color scheme.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A circular arc gauge for goals, scores or ring-style progress (0..1).
///
/// Draws a track ring plus a colored arc for [fraction], starting at 12 o'clock
/// clockwise. An optional [center] widget (for example a score or step count)
/// is centered inside the ring. Size it with a parent such as
/// `SizedBox.square(dimension: 56)` — without a child, [CustomPaint] collapses
/// to zero under loose constraints.
class HealthRingGauge extends StatelessWidget {
  const HealthRingGauge({
    super.key,
    required this.fraction,
    required this.color,
    this.trackColor,
    this.strokeWidth = 5,
    this.center,
  });

  /// Progress in the 0..1 range; values outside are clamped.
  final double fraction;

  /// Color of the progress arc.
  final Color color;

  /// Color of the full ring track; defaults to the theme's container color.
  final Color? trackColor;

  /// Thickness of both the track and the progress arc.
  final double strokeWidth;

  /// Optional widget drawn in the center of the ring.
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final track =
        trackColor ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    return CustomPaint(
      painter: _HealthRingPainter(
        fraction: fraction.clamp(0.0, 1.0).toDouble(),
        color: color,
        trackColor: track,
        strokeWidth: strokeWidth,
      ),
      child: center == null ? null : Center(child: center),
    );
  }
}

class _HealthRingPainter extends CustomPainter {
  _HealthRingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(arcRect, 0, 2 * math.pi, false, track);

    if (fraction > 0) {
      final arc = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, -math.pi / 2, 2 * math.pi * fraction, false, arc);
    }
  }

  @override
  bool shouldRepaint(_HealthRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// A thin rounded horizontal progress bar for goal / target rows.
///
/// [fraction] is clamped to 0..1; the bar fills the width it is given.
class HealthProgressBar extends StatelessWidget {
  const HealthProgressBar({
    super.key,
    required this.fraction,
    required this.color,
    this.trackColor,
    this.height = 6,
  });

  /// Progress in the 0..1 range; values outside are clamped.
  final double fraction;

  /// Color of the filled portion.
  final Color color;

  /// Color of the unfilled track; defaults to the theme's container color.
  final Color? trackColor;

  /// Bar thickness in logical pixels.
  final double height;

  @override
  Widget build(BuildContext context) {
    final track =
        trackColor ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    final value = fraction.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Stack(
        children: [
          Container(height: height, color: track),
          FractionallySizedBox(
            widthFactor: value,
            child: Container(height: height, color: color),
          ),
        ],
      ),
    );
  }
}
