// Vendored from veysel-ozdemir/vitalyzer (MIT License).
// Source: lib/presentation/widget/nutrient_bar_chart.dart
// (commit dbde3a5a36c0efe9dfa4e5476b6ee7f859c30c66).
// Copyright (c) 2025 Veysel Ozdemir — see THIRD_PARTY_NOTICES.md; full MIT
// license text is in the source repository's LICENSE.
// Adapted for Luminous: Material colors replaced with SemanticColor tones,
// labels/unit are explicit props, and bars live inside a host FCard.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Three target-vs-intake nutrient bars (carbs, protein, fat).
///
/// Pure presentation: values, targets, labels and tones are supplied by the
/// caller. Values above the target clamp the fill at 100%, while the text keeps
/// showing the real intake.
class MealNutrientTargetBars extends StatelessWidget {
  const MealNutrientTargetBars({
    super.key,
    required this.carbs,
    required this.proteins,
    required this.fats,
    required this.carbsMaxGram,
    required this.proteinsMaxGram,
    required this.fatsMaxGram,
    this.title,
    this.carbsLabel = 'Carbs',
    this.proteinsLabel = 'Protein',
    this.fatsLabel = 'Fat',
    this.gramUnit = 'g',
    this.carbsTone = SemanticColor.warning,
    this.proteinsTone = SemanticColor.info,
    this.fatsTone = SemanticColor.primary,
  });

  final double carbs;
  final double proteins;
  final double fats;
  final double carbsMaxGram;
  final double proteinsMaxGram;
  final double fatsMaxGram;
  final String? title;
  final String carbsLabel;
  final String proteinsLabel;
  final String fatsLabel;
  final String gramUnit;
  final SemanticColor carbsTone;
  final SemanticColor proteinsTone;
  final SemanticColor fatsTone;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final trimmedTitle = title?.trim();
    final rows = <_NutrientBarData>[
      _NutrientBarData(
        label: carbsLabel,
        value: carbs,
        max: carbsMaxGram,
        tone: carbsTone,
      ),
      _NutrientBarData(
        label: proteinsLabel,
        value: proteins,
        max: proteinsMaxGram,
        tone: proteinsTone,
      ),
      _NutrientBarData(
        label: fatsLabel,
        value: fats,
        max: fatsMaxGram,
        tone: fatsTone,
      ),
    ];

    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (trimmedTitle != null && trimmedTitle.isNotEmpty) ...[
              Text(
                trimmedTitle,
                style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Spacing.md),
            ],
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: Spacing.md),
              _NutrientTargetBar(data: rows[i], gramUnit: gramUnit),
            ],
          ],
        ),
      ),
    );
  }
}

class _NutrientBarData {
  const _NutrientBarData({
    required this.label,
    required this.value,
    required this.max,
    required this.tone,
  });

  final String label;
  final double value;
  final double max;
  final SemanticColor tone;
}

class _NutrientTargetBar extends StatelessWidget {
  const _NutrientTargetBar({required this.data, required this.gramUnit});

  final _NutrientBarData data;
  final String gramUnit;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;
    final safeValue = data.value.isFinite && data.value > 0 ? data.value : 0.0;
    final safeMax = data.max.isFinite && data.max > 0 ? data.max : 0.0;
    final progress = safeMax <= 0
        ? 0.0
        : (safeValue / safeMax).clamp(0.0, 1.0).toDouble();
    final percent = (progress * 100).round();
    final valueText =
        '${_formatAmount(safeValue)}/${_formatAmount(safeMax)} $gramUnit';

    return Semantics(
      label: data.label,
      value: '$valueText, $percent%',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    data.label,
                    style: typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                Text(
                  valueText,
                  style: typography.body.xs.copyWith(
                    color: neutral.solid(context),
                  ),
                ),
                const SizedBox(width: Spacing.xs),
                Text(
                  '$percent%',
                  style: typography.body.xs.copyWith(
                    color: data.tone.solid(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            SizedBox(
              height: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: data.tone.muted(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: data.tone.solid(context),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatAmount(double value) {
  if (!value.isFinite) return '0';
  final rounded = (value * 10).round() / 10;
  if ((rounded - rounded.roundToDouble()).abs() < 0.05) {
    return rounded.round().toString();
  }
  return rounded.toStringAsFixed(1);
}
