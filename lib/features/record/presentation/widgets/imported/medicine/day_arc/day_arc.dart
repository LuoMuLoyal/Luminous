// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Sources: lib/features/today/presentation/widgets/day_arc.dart,
//          day_arc_painter.dart, day_arc_view.dart
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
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
// Adapted for Luminous: clock timer, route observer and animated chip removed;
// host color tokens replace hardcoded whites/blacks, reduce-motion skips the
// reveal, and tap selection stays a controlled callback.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'math.dart';

class DayArcGeometry {
  DayArcGeometry._({
    required this.size,
    required this.arcRect,
    required this.center,
    required this.radiusX,
    required this.radiusY,
    required this.trackPath,
  });

  factory DayArcGeometry.forSize(Size size) {
    const sideInset = 12.0;
    const topInset = 10.0;
    const bottomInset = 6.0;
    final radiusX = math.max(1.0, size.width / 2 - sideInset);
    final radiusY = math.max(1.0, size.height - topInset - bottomInset);
    final center = Offset(size.width / 2, size.height - bottomInset);
    final rect = Rect.fromCenter(
      center: center,
      width: radiusX * 2,
      height: radiusY * 2,
    );
    return DayArcGeometry._(
      size: size,
      arcRect: rect,
      center: center,
      radiusX: radiusX,
      radiusY: radiusY,
      trackPath: Path()..addArc(rect, math.pi, math.pi),
    );
  }

  final Size size;
  final Rect arcRect;
  final Offset center;
  final double radiusX;
  final double radiusY;
  final Path trackPath;

  Offset pointAt(double fraction, bool rtl) =>
      DayArcMath.pointOnArc(fraction: fraction, size: size, rtl: rtl);

  Offset normalAt(double fraction, bool rtl) =>
      DayArcMath.normalOnArc(fraction: fraction, size: size, rtl: rtl);

  double markAngleAt(double fraction, bool rtl) =>
      DayArcMath.markAngle(fraction: fraction, size: size, rtl: rtl);

  Path pastPath(double fraction, bool rtl) {
    final progress = fraction.clamp(0.0, 1.0);
    if (progress <= 0.0001) return Path();
    if (rtl) {
      return Path()..addArc(arcRect, math.pi * 2, -math.pi * progress);
    }
    return Path()..addArc(arcRect, math.pi, math.pi * progress);
  }
}

/// Static day dome showing scheduled doses and a time orb.
class DayArc extends StatelessWidget {
  const DayArc({
    super.key,
    required this.doses,
    required this.selectedDay,
    this.height = 96,
    this.now,
    this.onDoseTap,
    this.center,
    this.semanticsLabel,
  });

  final List<DayArcDose> doses;
  final DateTime selectedDay;
  final double height;
  final DateTime? now;
  final ValueChanged<DayArcDose>? onDoseTap;
  final Widget? center;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final current = now ?? DateTime.now();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final accent = SemanticColor.primary.solid(context);
    final track = SemanticColor.primary.muted(context);
    final foreground = SemanticColor.neutral.solid(context);
    final lateColor = SemanticColor.destructive.solid(context);
    final marks = DayArcMath.marksFor(doses);
    final past = DayArcMath.pastFraction(
      selectedDay: selectedDay,
      now: current,
    );
    final isToday = DayArcMath.isToday(selectedDay, current);
    final orbFraction = DayArcMath.fractionForTime(current);
    final taken = doses
        .where((dose) => dose.state == DayArcMarkState.taken)
        .length;
    final label =
        semanticsLabel ?? 'Dose day arc: $taken of ${doses.length} taken';
    final shown = reduceMotion ? 1.0 : 0.0;

    return Semantics(
      container: true,
      label: label,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final geometry = DayArcGeometry.forSize(size);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: onDoseTap == null
                  ? null
                  : (details) {
                      DayArcDose? nearest;
                      var best = 22.0;
                      for (final mark in marks) {
                        final point =
                            geometry.pointAt(mark.fraction, rtl) +
                            geometry.normalAt(mark.fraction, rtl) *
                                mark.radialOffset;
                        final distance =
                            (point - details.localPosition).distance;
                        if (distance <= best) {
                          best = distance;
                          nearest = mark.dose;
                        }
                      }
                      if (nearest != null) onDoseTap!(nearest);
                    },
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: shown, end: 1),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: MotionTokens.entrance,
                builder: (context, reveal, _) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: DayArcPainter(
                              geometry: geometry,
                              marks: marks,
                              pastFraction: past,
                              rtl: rtl,
                              reveal: reveal,
                              accent: accent,
                              track: track,
                              foreground: foreground,
                              lateColor: lateColor,
                            ),
                          ),
                        ),
                      ),
                      if (center != null)
                        Positioned.fill(
                          child: Align(
                            alignment: const Alignment(0, 0.06),
                            child: center,
                          ),
                        ),
                      if (isToday)
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Transform.translate(
                            offset:
                                geometry.pointAt(orbFraction, rtl) -
                                const Offset(7, 7),
                            child: _DayArcOrb(color: accent),
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DayArcOrb extends StatelessWidget {
  const _DayArcOrb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
          width: 1.5,
        ),
      ),
    );
  }
}

class DayArcPainter extends CustomPainter {
  DayArcPainter({
    required this.geometry,
    required this.marks,
    required this.pastFraction,
    required this.rtl,
    required this.reveal,
    required this.accent,
    required this.track,
    required this.foreground,
    required this.lateColor,
  });

  final DayArcGeometry geometry;
  final List<DayArcMark> marks;
  final double pastFraction;
  final bool rtl;
  final double reveal;
  final Color accent;
  final Color track;
  final Color foreground;
  final Color lateColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15.2
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, [
        accent.withValues(alpha: 0.30),
        accent.withValues(alpha: 0.04),
      ]);
    canvas.drawPath(geometry.trackPath, edge);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawPath(geometry.trackPath, trackPaint);

    if (pastFraction > 0.0001) {
      final pastPath = geometry.pastPath(pastFraction, rtl);
      canvas.drawPath(pastPath, edge);
      canvas.drawPath(
        pastPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = accent.withValues(alpha: 0.55),
      );
    }

    for (var index = 0; index < marks.length; index++) {
      final mark = marks[index];
      final stagger = (index * 40) / 1000;
      final local = reveal <= 0
          ? 1.0
          : ((reveal * 0.58 - stagger) / 0.26).clamp(0.0, 1.0);
      if (local <= 0) continue;
      _paintMark(canvas, mark, local);
    }
  }

  void _paintMark(Canvas canvas, DayArcMark mark, double local) {
    final point =
        geometry.pointAt(mark.fraction, rtl) +
        geometry.normalAt(mark.fraction, rtl) * mark.radialOffset;
    final angle = geometry.markAngleAt(mark.fraction, rtl);
    final scale = 0.72 + 0.28 * local;
    final bar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: 4 * scale,
        height: 16 * scale,
      ),
      Radius.circular(2 * scale),
    );
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(angle);
    switch (mark.dose.state) {
      case DayArcMarkState.taken:
        canvas.drawRRect(bar, Paint()..color = accent.withValues(alpha: local));
      case DayArcMarkState.skipped:
        canvas.drawRRect(
          bar,
          Paint()..color = foreground.withValues(alpha: 0.22 * local),
        );
      case DayArcMarkState.upcoming:
        canvas.drawRRect(
          bar.deflate(0.7),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = foreground.withValues(alpha: 0.55 * local),
        );
      case DayArcMarkState.late:
        canvas.drawRRect(
          bar,
          Paint()..color = lateColor.withValues(alpha: 0.8 * local),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DayArcPainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      !listEquals(oldDelegate.marks, marks) ||
      oldDelegate.pastFraction != pastFraction ||
      oldDelegate.rtl != rtl ||
      oldDelegate.reveal != reveal ||
      oldDelegate.accent != accent ||
      oldDelegate.track != track ||
      oldDelegate.foreground != foreground ||
      oldDelegate.lateColor != lateColor;
}
