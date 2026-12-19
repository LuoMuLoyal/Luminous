// Vendored from ovishkh/Cal-AI (MIT License).
// Source: lib/widgets/nutrition_card.dart, lib/widgets/nutrition_chart.dart,
// lib/models/nutrition_info.dart
// (commit 76f306269406279785ae0607f4c61e5921d6ab89).
// Copyright (c) 2024 Ovi Shekh — see THIRD_PARTY_NOTICES.md; full MIT license
// text is in the source repository's LICENSE.
// Adapted for Luminous: Firebase/GetX removed; typed explicit props replace
// dynamic maps, and fl_chart is replaced with a CustomPainter donut. Luminous
// SemanticColor/Spacing/typography tokens and material_ui are used throughout.
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// One macro segment rendered by [MealMacroBreakdownCard].
class MealMacroSlice {
  const MealMacroSlice({
    required this.label,
    required this.grams,
    required this.tone,
  });

  final String label;
  final double grams;
  final SemanticColor tone;
}

/// Nutrition breakdown card with a macro donut, health score and tips.
///
/// Pure presentation: callers supply all macro values and display labels.
class MealMacroBreakdownCard extends StatelessWidget {
  const MealMacroBreakdownCard({
    super.key,
    required this.foodName,
    required this.calories,
    required this.slices,
    this.description,
    this.healthScore,
    this.healthMax = 10,
    this.healthLabel = 'Health',
    this.centerLabel = 'Total',
    this.gramUnit = 'g',
    this.kcalUnit = 'kcal',
    this.tipsTitle = 'Nutrition tips',
    this.tips = const <String>[],
    this.emptyLabel = 'No macro data',
  });

  final String foodName;
  final int calories;
  final List<MealMacroSlice> slices;
  final String? description;
  final int? healthScore;
  final int healthMax;
  final String healthLabel;
  final String centerLabel;
  final String gramUnit;
  final String kcalUnit;
  final String tipsTitle;
  final List<String> tips;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;
    final active = <MealMacroSlice>[];
    var total = 0.0;
    for (final slice in slices) {
      if (slice.grams.isFinite && slice.grams > 0) {
        active.add(slice);
        total += slice.grams;
      }
    }
    final fractions = <double>[for (final slice in active) slice.grams / total];
    final colors = <Color>[
      for (final slice in active) slice.tone.solid(context),
    ];
    final descriptionText = description?.trim();
    final visibleTips = tips
        .map((tip) => tip.trim())
        .where((tip) => tip.isNotEmpty)
        .toList(growable: false);

    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: Spacing.xl2),
            if (active.isEmpty)
              Text(
                emptyLabel,
                style: typography.body.sm.copyWith(
                  color: neutral.solid(context),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final donut = _MacroDonut(
                    fractions: fractions,
                    colors: colors,
                    centerLabel: centerLabel,
                    totalText: '${_formatGrams(total)} $gramUnit',
                  );
                  final legend = _MacroLegend(
                    slices: active,
                    fractions: fractions,
                    gramUnit: gramUnit,
                  );
                  if (constraints.maxWidth < 300) {
                    return Column(
                      children: [
                        Center(child: donut),
                        const SizedBox(height: Spacing.xl),
                        legend,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      donut,
                      const SizedBox(width: Spacing.xl),
                      Expanded(child: legend),
                    ],
                  );
                },
              ),
            if (descriptionText != null && descriptionText.isNotEmpty) ...[
              const SizedBox(height: Spacing.xl),
              Divider(height: 1, color: neutral.border(context)),
              const SizedBox(height: Spacing.md),
              Text(
                descriptionText,
                style: typography.body.sm.copyWith(
                  color: neutral.solid(context),
                ),
              ),
            ],
            if (visibleTips.isNotEmpty) ...[
              const SizedBox(height: Spacing.xl),
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: SemanticColor.warning.solid(context),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      tipsTitle,
                      style: typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              for (var i = 0; i < visibleTips.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == visibleTips.length - 1 ? 0.0 : Spacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: SemanticColor.primary.solid(context),
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox.square(dimension: 5),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(visibleTips[i], style: typography.body.xs),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;
    const primary = SemanticColor.primary;
    const warning = SemanticColor.warning;
    final score = healthScore;
    final healthTone = _healthTone(score);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary.muted(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.restaurant_rounded,
            color: primary.solid(context),
            size: 22,
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                foodName,
                style: typography.body.lg.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 15,
                    color: warning.solid(context),
                  ),
                  const SizedBox(width: Spacing.xs),
                  Flexible(
                    child: Text(
                      '$calories $kcalUnit',
                      style: typography.body.xs.copyWith(
                        color: neutral.solid(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (score != null) ...[
          const SizedBox(width: Spacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: healthTone.muted(context),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: healthTone.border(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 13,
                  color: healthTone.solid(context),
                ),
                const SizedBox(width: 4),
                Text(
                  '$healthLabel $score/$healthMax',
                  style: typography.body.xs.copyWith(
                    color: healthTone.solid(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MacroDonut extends StatelessWidget {
  const _MacroDonut({
    required this.fractions,
    required this.colors,
    required this.centerLabel,
    required this.totalText,
  });

  final List<double> fractions;
  final List<Color> colors;
  final String centerLabel;
  final String totalText;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;

    return Semantics(
      label: '$centerLabel $totalText',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 148,
          child: CustomPaint(
            painter: _MacroDonutPainter(
              fractions: fractions,
              colors: colors,
              trackColor: neutral.muted(context),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel,
                    style: typography.body.xs.copyWith(
                      color: neutral.solid(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    totalText,
                    style: typography.body.xl.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MacroLegend extends StatelessWidget {
  const _MacroLegend({
    required this.slices,
    required this.fractions,
    required this.gramUnit,
  });

  final List<MealMacroSlice> slices;
  final List<double> fractions;
  final String gramUnit;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;

    return Column(
      children: [
        for (var i = 0; i < slices.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.md),
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: slices[i].tone.solid(context),
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 10),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        slices[i].label,
                        style: typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: Spacing.xs),
                    Text(
                      '${(fractions[i] * 100).round()}%',
                      style: typography.body.xs.copyWith(
                        color: neutral.solid(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                '${_formatGrams(slices[i].grams)} $gramUnit',
                style: typography.body.xs.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MacroDonutPainter extends CustomPainter {
  const _MacroDonutPainter({
    required this.fractions,
    required this.colors,
    required this.trackColor,
  });

  final List<double> fractions;
  final List<Color> colors;
  final Color trackColor;

  static const double _strokeWidth = 16;
  static const double _gapRadians = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    var start = -math.pi / 2;
    for (var i = 0; i < fractions.length; i++) {
      final fullSweep = 2 * math.pi * fractions[i];
      final gap = fractions.length > 1 ? _gapRadians : 0.0;
      final sweep = math.max(0.0, fullSweep - gap);
      if (sweep > 0) {
        final segment = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeCap = StrokeCap.butt
          ..color = colors[i];
        canvas.drawArc(rect, start + gap / 2, sweep, false, segment);
      }
      start += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _MacroDonutPainter oldDelegate) {
    if (oldDelegate.trackColor != trackColor ||
        oldDelegate.fractions.length != fractions.length ||
        oldDelegate.colors.length != colors.length) {
      return true;
    }
    for (var i = 0; i < fractions.length; i++) {
      if (oldDelegate.fractions[i] != fractions[i] ||
          oldDelegate.colors[i] != colors[i]) {
        return true;
      }
    }
    return false;
  }
}

SemanticColor _healthTone(int? score) {
  if (score == null) return SemanticColor.neutral;
  if (score >= 8) return SemanticColor.success;
  if (score >= 5) return SemanticColor.warning;
  return SemanticColor.destructive;
}

String _formatGrams(double value) {
  if (!value.isFinite) return '0';
  final rounded = (value * 10).round() / 10;
  if ((rounded - rounded.roundToDouble()).abs() < 0.05) {
    return rounded.round().toString();
  }
  return rounded.toStringAsFixed(1);
}
