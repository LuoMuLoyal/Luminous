// Vendored from Parthmagdum/FITNS (MIT License).
// Source: lib/features/body/weight_trend_card.dart
// Commit: fed7119 (https://github.com/Parthmagdum/FITNS/commit/fed7119)
// Copyright (c) 2026 Parth Magdum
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
// Adapted for Luminous: ConsumerWidget/provider coupling removed; weigh-ins,
// labels and a weight formatter are explicit props. FITNS SectionCard replaced
// with FCard, Material import switched to material_ui, and FITNS palette values
// replaced with Luminous SemanticColor/Forui tokens. Painter math unchanged.
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'weight_insights.dart';

export 'weight_insights.dart' show WeighIn, movingAverage, weeklyWeightChange;

/// The last [days] of weigh-ins: each one as a dot, the 7-day average as a
/// line through them, and which way — and how fast — it is heading.
class WeightTrendCard extends StatelessWidget {
  const WeightTrendCard({
    super.key,
    required this.weighIns,
    this.days = 90,
    this.formatWeight,
    this.movingAverageDays = 7,
    this.collectingLabel = 'Keep weighing in — a trend shows after a week.',
    this.steadyLabel = 'Holding steady',
    this.weeklyHeadlineBuilder,
    this.noteLabel =
        'From the last 4 weeks of weigh-ins. Daily swings of water weight '
        'are normal — watch the line, not the dots.',
  });

  /// Weigh-ins in any order (the card sorts newest first internally).
  final List<WeighIn> weighIns;

  /// How many days of history to plot (defaults to the original 90 days).
  final int days;

  /// Formats an absolute gram value for the headline, e.g. `0.4 kg`.
  ///
  /// Defaults to kilograms with one decimal place.
  final String Function(int grams)? formatWeight;

  /// Window used for the smoothed average line.
  final int movingAverageDays;

  /// Headline shown while there is not enough data for a weekly slope.
  final String collectingLabel;

  /// Headline shown when the weekly change is under the steady threshold.
  final String steadyLabel;

  /// Builds the losing/gaining headline from the weekly change in grams and
  /// whether weight is increasing. Defaults to English copy.
  final String Function(int grams, bool gaining)? weeklyHeadlineBuilder;

  /// Explanatory line under the headline.
  final String noteLabel;

  @override
  Widget build(BuildContext context) {
    if (weighIns.length < 2) return const SizedBox.shrink();

    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final accent = SemanticColor.primary.solid(context);
    final muted = SemanticColor.neutral.solid(context);
    final formatter = formatWeight ?? _defaultWeightLabel;

    final all = [...weighIns]..sort((a, b) => b.at.compareTo(a.at));
    final newest = all.first.at;
    final shown = [
      for (final w in all)
        if (newest.difference(w.at).inDays < days) w,
    ].reversed.toList();
    final weekly = weeklyWeightChange(all);

    final String headline;
    if (weekly == null) {
      headline = collectingLabel;
    } else if (weekly.abs() < 50) {
      headline = steadyLabel;
    } else {
      final grams = weekly.abs().round();
      headline =
          weeklyHeadlineBuilder?.call(grams, weekly > 0) ??
          '${weekly < 0 ? 'Losing' : 'Gaining'} about '
              '${formatter(grams)} a week';
    }
    final trendIcon = weekly == null || weekly.abs() < 50
        ? Icons.trending_flat
        : weekly < 0
        ? Icons.trending_down
        : Icons.trending_up;

    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(trendIcon, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    headline,
                    style: typography.body.sm.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (weekly != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  noteLabel,
                  style: typography.body.xs.copyWith(color: muted),
                ),
              ),
            if (shown.length >= 2) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 140,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _WeightTrendPainter(
                    points: shown,
                    average: movingAverage(shown, days: movingAverageDays),
                    dot: accent.withValues(alpha: 0.45),
                    line: accent,
                    grid: colors.border,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    DateFormat('d MMM').format(shown.first.at),
                    style: typography.body.xs2.copyWith(color: muted),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('d MMM').format(shown.last.at),
                    style: typography.body.xs2.copyWith(color: muted),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _defaultWeightLabel(int grams) {
  final kg = grams / 1000;
  return '${kg.toStringAsFixed(1)} kg';
}

class _WeightTrendPainter extends CustomPainter {
  _WeightTrendPainter({
    required this.points,
    required this.average,
    required this.dot,
    required this.line,
    required this.grid,
  });

  final List<WeighIn> points;
  final List<WeighIn> average;
  final Color dot;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final start = points.first.at;
    final span = math.max(points.last.at.difference(start).inMinutes, 1);
    var low = points.map((p) => p.grams).reduce(math.min);
    var high = points.map((p) => p.grams).reduce(math.max);
    // At least a kilo of range, so a flat week isn't drawn as a cliff.
    if (high - low < 1000) {
      final mid = (high + low) ~/ 2;
      low = mid - 500;
      high = mid + 500;
    }
    const pad = 8.0;
    Offset at(WeighIn w) => Offset(
      pad + (size.width - 2 * pad) * w.at.difference(start).inMinutes / span,
      pad + (size.height - 2 * pad) * (1 - (w.grams - low) / (high - low)),
    );

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = pad + (size.height - 2 * pad) * f;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final dotPaint = Paint()..color = dot;
    for (final p in points) {
      canvas.drawCircle(at(p), 3, dotPaint);
    }

    final path = Path()..moveTo(at(average.first).dx, at(average.first).dy);
    for (final p in average.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_WeightTrendPainter old) =>
      old.points != points ||
      old.average != average ||
      old.line != line ||
      old.dot != dot ||
      old.grid != grid;
}
