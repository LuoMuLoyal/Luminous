// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Sources: lib/features/today/presentation/widgets/day_arc_math.dart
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
// Adapted for Luminous: dose state mapping lives in the host adapter; this file
// keeps the pure arc geometry, time fraction and overlap stacking math.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

enum DayArcMarkState { taken, upcoming, late, skipped }

@immutable
class DayArcDose {
  const DayArcDose({
    required this.identityKey,
    required this.medicationName,
    required this.scheduledAt,
    required this.state,
  });

  final String identityKey;
  final String medicationName;
  final DateTime scheduledAt;
  final DayArcMarkState state;
}

@immutable
class DayArcMark {
  const DayArcMark({
    required this.dose,
    required this.fraction,
    required this.radialOffset,
  });

  final DayArcDose dose;
  final double fraction;
  final double radialOffset;

  @override
  bool operator ==(Object other) =>
      other is DayArcMark &&
      other.dose.identityKey == dose.identityKey &&
      other.dose.state == dose.state &&
      other.fraction == fraction &&
      other.radialOffset == radialOffset;

  @override
  int get hashCode =>
      Object.hash(dose.identityKey, dose.state, fraction, radialOffset);
}

abstract final class DayArcMath {
  static const int startMinutes = 4 * 60;
  static const int endMinutes = 24 * 60;
  static const int spanMinutes = endMinutes - startMinutes;

  static double fractionForMinutes(int minutes) =>
      ((minutes - startMinutes) / spanMinutes).clamp(0.0, 1.0);

  static double fractionForTime(DateTime time) =>
      fractionForMinutes(time.hour * 60 + time.minute);

  static bool isToday(DateTime selectedDay, DateTime now) =>
      selectedDay.year == now.year &&
      selectedDay.month == now.month &&
      selectedDay.day == now.day;

  static double pastFraction({
    required DateTime selectedDay,
    required DateTime now,
  }) {
    final selected = DateTime(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    final comparison = selected.compareTo(today);
    if (comparison < 0) return 1;
    if (comparison > 0) return 0;
    return fractionForTime(now);
  }

  static double directedFraction(double fraction, {required bool rtl}) {
    final clamped = fraction.clamp(0.0, 1.0).toDouble();
    return rtl ? 1 - clamped : clamped;
  }

  static Offset pointOnArc({
    required double fraction,
    required Size size,
    required bool rtl,
    double sideInset = 12,
    double topInset = 10,
    double bottomInset = 6,
  }) {
    final directed = directedFraction(fraction, rtl: rtl);
    final angle = math.pi + directed * math.pi;
    final radiusX = math.max(1.0, size.width / 2 - sideInset);
    final radiusY = math.max(1.0, size.height - topInset - bottomInset);
    final center = Offset(size.width / 2, size.height - bottomInset);
    return Offset(
      center.dx + radiusX * math.cos(angle),
      center.dy + radiusY * math.sin(angle),
    );
  }

  static Offset normalOnArc({
    required double fraction,
    required Size size,
    required bool rtl,
    double sideInset = 12,
    double topInset = 10,
    double bottomInset = 6,
  }) {
    final directed = directedFraction(fraction, rtl: rtl);
    final angle = math.pi + directed * math.pi;
    final radiusX = math.max(1.0, size.width / 2 - sideInset);
    final radiusY = math.max(1.0, size.height - topInset - bottomInset);
    final nx = radiusY * math.cos(angle);
    final ny = radiusX * math.sin(angle);
    final length = math.sqrt(nx * nx + ny * ny);
    if (length <= 0.0001) return const Offset(0, -1);
    return Offset(nx / length, ny / length);
  }

  static double markAngle({
    required double fraction,
    required Size size,
    required bool rtl,
  }) {
    final normal = normalOnArc(fraction: fraction, size: size, rtl: rtl);
    return math.atan2(-normal.dx, normal.dy);
  }

  static List<DayArcMark> marksFor(List<DayArcDose> doses) {
    final sorted = List<DayArcDose>.of(doses)
      ..sort((a, b) {
        final byTime = a.scheduledAt.compareTo(b.scheduledAt);
        return byTime != 0 ? byTime : a.identityKey.compareTo(b.identityKey);
      });
    final fractions = <double>[
      for (final dose in sorted) fractionForTime(dose.scheduledAt),
    ];
    final offsets = stackedRadialOffsets(fractions);
    return <DayArcMark>[
      for (var index = 0; index < sorted.length; index++)
        DayArcMark(
          dose: sorted[index],
          fraction: fractions[index],
          radialOffset: offsets[index],
        ),
    ];
  }

  static List<double> stackedRadialOffsets(
    List<double> fractions, {
    double threshold = 0.012,
    double step = 6,
  }) {
    final offsets = List<double>.filled(fractions.length, 0);
    final order = List<int>.generate(fractions.length, (i) => i)
      ..sort((a, b) {
        final byValue = fractions[a].compareTo(fractions[b]);
        return byValue != 0 ? byValue : a.compareTo(b);
      });
    var start = 0;
    while (start < order.length) {
      var end = start;
      while (end + 1 < order.length &&
          (fractions[order[end + 1]] - fractions[order[start]]).abs() <=
              threshold) {
        end++;
      }
      final count = end - start + 1;
      for (var index = 0; index < count; index++) {
        offsets[order[start + index]] = (index - (count - 1) / 2) * step;
      }
      start = end + 1;
    }
    return offsets;
  }
}
