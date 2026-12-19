// Vendored from qtuwn/Calories-Tracking (MIT License).
// Source: lib/features/home/presentation/widgets/home_water_weight_section.dart
// (commit 2897c97f1be2917dfa75d3991f4f702126cb972f).
// Copyright (c) 2026 qtuwn — see THIRD_PARTY_NOTICES.md; full MIT license text
// is in the source repository's LICENSE.
// Adapted for Luminous: Riverpod/water flow stripped out; _WaterCard becomes a
// pure tile driven by amount/goal/callback props with SemanticColor tokens.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Water-intake tile with total, goal, progress bar and quick-add buttons.
///
/// Pure presentation: supply [amountMl], [goalMl] and optional callbacks. Null
/// callbacks disable their corresponding quick-add button.
class MealHydrationTile extends StatelessWidget {
  const MealHydrationTile({
    super.key,
    required this.amountMl,
    required this.goalMl,
    this.title = 'Hydration',
    this.unitLabel = 'ml',
    this.goalLabel = 'Goal',
    this.onAdd250,
    this.onAdd500,
    this.onCustomTap,
    this.add250Label = '+250 ml',
    this.add500Label = '+500 ml',
    this.customTooltip,
    this.isLoading = false,
    this.tone = SemanticColor.info,
  });

  final double amountMl;
  final double goalMl;
  final String title;
  final String unitLabel;
  final String goalLabel;
  final VoidCallback? onAdd250;
  final VoidCallback? onAdd500;
  final VoidCallback? onCustomTap;
  final String add250Label;
  final String add500Label;
  final String? customTooltip;
  final bool isLoading;
  final SemanticColor tone;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;
    final safeAmount = amountMl.isFinite && amountMl > 0 ? amountMl : 0.0;
    final safeGoal = goalMl.isFinite && goalMl > 0 ? goalMl : 0.0;
    final progress = safeGoal <= 0
        ? 0.0
        : (safeAmount / safeGoal).clamp(0.0, 1.0).toDouble();
    final percentage = (progress * 100).round();
    final amountText = '${_formatMl(safeAmount)} $unitLabel';
    final goalText = '$goalLabel ${_formatMl(safeGoal)} $unitLabel';

    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.muted(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.water_drop_rounded,
                    color: tone.solid(context),
                    size: 21,
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onCustomTap != null)
                  IconButton(
                    onPressed: isLoading ? null : onCustomTap,
                    icon: Icon(
                      Icons.add_circle_outline_rounded,
                      color: tone.solid(context),
                    ),
                    tooltip: customTooltip,
                  ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
                child: Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: tone.solid(context),
                    ),
                  ),
                ),
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          amountText,
                          style: typography.body.xl2.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          goalText,
                          style: typography.body.xs.copyWith(
                            color: neutral.solid(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Text(
                    '$percentage%',
                    style: typography.body.sm.copyWith(
                      color: tone.solid(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              Semantics(
                label: title,
                value: '$amountText / $goalText',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: tone.muted(context),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      tone.solid(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final quick250 = OutlinedButton.icon(
                    onPressed: onAdd250,
                    icon: const Icon(Icons.local_drink_outlined, size: 18),
                    label: Text(
                      add250Label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tone.solid(context),
                      side: BorderSide(color: tone.border(context)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                  final quick500 = FilledButton.icon(
                    onPressed: onAdd500,
                    icon: const Icon(Icons.water_drop_outlined, size: 18),
                    label: Text(
                      add500Label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: tone.solid(context),
                      foregroundColor: tone.foreground(context),
                      disabledBackgroundColor: tone.disabled(context),
                      disabledForegroundColor: tone.foreground(context),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                  if (constraints.maxWidth < 270) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        quick250,
                        const SizedBox(height: Spacing.sm),
                        quick500,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: quick250),
                      const SizedBox(width: Spacing.md),
                      Expanded(child: quick500),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatMl(double value) {
  if (!value.isFinite) return '0';
  return value.round().toString();
}
