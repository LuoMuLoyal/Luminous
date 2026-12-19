// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/core/theme/motion.dart (subset needed by ported widgets)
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
// Adapted for Luminous: renamed Motion to MedMotion to avoid colliding with
// host motion tokens; only the springs, durations, curves and helpers used by
// the blister strip / press-scale / calendar ports are kept.
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// The motion subset shared by the ported medication widgets.
abstract final class MedMotion {
  // Springs.
  static const SpringDescription smooth = SpringDescription(
    mass: 1,
    stiffness: 195,
    damping: 27.9,
  );
  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 322.5,
    damping: 30.9,
  );
  static const SpringDescription bouncy = SpringDescription(
    mass: 1,
    stiffness: 157.9,
    damping: 18.1,
  );
  static const SpringDescription press = SpringDescription(
    mass: 1,
    stiffness: 815.6,
    damping: 45.7,
  );

  // Durations.
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration entrance = Duration(milliseconds: 360);

  /// Blister strip: initial stagger and one-shot fill drop.
  static const Duration blisterStagger = Duration(milliseconds: 20);
  static const Duration blisterReveal = Duration(milliseconds: 160);
  static const Duration blisterEntrance = Duration(milliseconds: 280);
  static const double blisterDropDistance = 44;
  static const double blisterDropRotation = 24;
  static const double blisterDropScale = 0.6;
  static const double blisterLandSquash = 0.08;

  // Curves (fades/layout where a spring cannot be expressed).
  static const Curve easeOut = Cubic(0.2, 0.8, 0.2, 1);
  static const Curve easeIn = Cubic(0.4, 0.0, 0.6, 1.0);
  static final Curve sheetCurve = SpringCurve(smooth, seconds: 0.8);

  /// Retargets [controller] from its current value *and velocity* toward
  /// [target]. Repeated calls never restart or stack.
  static void springTo(
    AnimationController controller,
    double target, {
    SpringDescription spring = snappy,
    bool reduceMotion = false,
    VoidCallback? onDone,
  }) {
    if (reduceMotion) {
      controller.value = target;
      onDone?.call();
      return;
    }
    final double from = controller.value;
    if ((from - target).abs() < 0.0005 && controller.velocity.abs() < 1) {
      controller.value = target;
      onDone?.call();
      return;
    }
    controller
      ..stop()
      ..animateWith(
        SpringSimulation(spring, from, target, controller.velocity),
      );
  }

  /// Collapses an implicit animation duration when the platform asks for
  /// reduced motion.
  static Duration respect(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}

/// Adapter that exposes a spring as a normalized [Curve] for routes.
class SpringCurve extends Curve {
  SpringCurve(this.spring, {this.seconds = 0.8})
    : _simulation = SpringSimulation(spring, 0, 1, 0);

  final SpringDescription spring;
  final double seconds;
  final SpringSimulation _simulation;

  @override
  double transformInternal(double t) {
    return _simulation.x(t * seconds);
  }
}
