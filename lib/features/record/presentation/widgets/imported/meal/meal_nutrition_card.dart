// Vendored layout models and meal/circle-progress patterns from
// vincentkims49/mobile-nutrition-app (MIT License).
// Source: lib/model/food-consumed.dart, lib/model/meal-consumed.dart,
// lib/screen/categorydata/mealconsumedtile.dart, circle_progress.dart
// Copyright (c) 2023 Vincent Kimanzi — see THIRD_PARTY_NOTICES.md.
// Adapted for Luminous: Firebase/Provider data removed; card reads today's
// meal timeline entries and uses Luminous theme tokens.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.nutrition_card` component.
class MealNutritionCardSection extends ConsumerWidget {
  const MealNutritionCardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null) return const SizedBox.shrink();
    final meals = dashboard.timeline
        .where((entry) => entry.type == RecordEntryType.meal)
        .toList(growable: false);
    if (meals.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final typography = context.theme.typography;
    final progress = (meals.length / 3).clamp(0.0, 1.0);

    return FCard(
      key: const Key('meal-nutrition-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 44,
                  child: CustomPaint(
                    painter: _CircleProgressPainter(
                      progress: progress,
                      trackColor: SemanticColor.primary.muted(context),
                      progressColor: SemanticColor.primary.solid(context),
                    ),
                    child: Center(
                      child: Text(
                        '${meals.length}/3',
                        style: typography.body.xs.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.recordMealNutritionTitle,
                        style: typography.body.md.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${meals.length} ${l10n.recordMealNutritionUnit}',
                        style: typography.body.xs.copyWith(
                          color: SemanticColor.neutral.solid(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            for (final meal in meals)
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 4,
                      height: 36,
                      decoration: BoxDecoration(
                        color: SemanticColor.primary.solid(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meal.rawTitle ?? meal.value ?? meal.time,
                            style: typography.body.sm.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meal.time,
                            style: typography.body.xs.copyWith(
                              color: SemanticColor.neutral.solid(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Circle progress painter adapted from Mobile Nutrition's `CircleProgress`.
class _CircleProgressPainter extends CustomPainter {
  const _CircleProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _CircleProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
