// Copyright 2023 Fries_I23
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Vendored from FriesI23/mhabit (Apache-2.0).
// Source: lib/widgets/_widgets/habit_progress_indicator.dart
// Commit: 4fa1ec3
// (https://github.com/FriesI23/mhabit/commit/4fa1ec3)
// Copyright 2023 Fries_I23
//
// Adapted for Luminous: external animated_check/material_design_icons removed;
// host tokens and SemanticIcons drive the ring and completed check, visible
// labels are caller-supplied for localisation, and reduced-motion skips the
// value transition.
import 'package:flutter/widgets.dart';
import 'package:luminous/core/design/design.dart';

/// Circular daily-progress ring with an optional completed check.
class HabitProgressRing extends StatelessWidget {
  const HabitProgressRing({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.size = 48,
    this.strokeWidth = 4,
    this.completed = false,
    this.showCompletedIcon = true,
    this.semanticsLabel,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final bool completed;
  final bool showCompletedIcon;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ring = SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _HabitRingPainter(
              value: clamped,
              color: color,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
            ),
          ),
          if (completed && showCompletedIcon)
            Icon(SemanticIcons.statusDone, size: size * 0.42, color: color),
        ],
      ),
    );

    final body = reduceMotion
        ? ring
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: clamped),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            builder: (context, animated, _) => SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(size),
                    painter: _HabitRingPainter(
                      value: animated,
                      color: color,
                      trackColor: trackColor,
                      strokeWidth: strokeWidth,
                    ),
                  ),
                  if (completed && showCompletedIcon)
                    Icon(
                      SemanticIcons.statusDone,
                      size: size * 0.42,
                      color: color,
                    ),
                ],
              ),
            ),
          );

    return Semantics(
      container: true,
      label: semanticsLabel,
      value: '${(clamped * 100).round()}%',
      child: ExcludeSemantics(child: body),
    );
  }
}

class _HabitRingPainter extends CustomPainter {
  _HabitRingPainter({
    required this.value,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    if (radius <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, 6.283185307179586, false, track);
    if (value <= 0) return;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -1.5707963267948966,
      6.283185307179586 * value,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _HabitRingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
