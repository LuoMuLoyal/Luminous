// Vendored from qtuwn/Calories-Tracking (MIT License).
// Source: lib/features/meal_plans/presentation/widgets/meal_plan_summary_card.dart
// (commit 2897c97f1be2917dfa75d3991f4f702126cb972f).
// Copyright (c) 2026 qtuwn — see THIRD_PARTY_NOTICES.md; full MIT license text
// is in the source repository's LICENSE.
// Adapted for Luminous: AppColors and the difficulty helper are replaced with
// SemanticColor tones and inline chips; provider/domain-free props are kept and
// display labels are exposed for localization.
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

/// Meal-plan summary card with goal, tags, macro stats and duration pills.
///
/// Pure presentation: no providers or domain entities are read. Pass formatted
/// labels through the label props when the surrounding UI is localized.
class MealPlanSummaryCard extends StatelessWidget {
  const MealPlanSummaryCard({
    super.key,
    required this.title,
    required this.goalLabel,
    required this.dailyCalories,
    required this.durationDays,
    required this.mealsPerDay,
    this.subtitle,
    this.proteinGrams,
    this.carbGrams,
    this.fatGrams,
    this.tags = const <String>[],
    this.difficultyLabel,
    this.isActive = false,
    this.activeLabel = 'Active',
    this.currentDayIndex,
    this.durationLabel,
    this.mealsLabel,
    this.proteinLabel = 'Protein',
    this.carbLabel = 'Carb',
    this.fatLabel = 'Fat',
    this.kcalUnit = 'kcal',
    this.gramUnit = 'g',
    this.tone = SemanticColor.primary,
    this.difficultyTone = SemanticColor.warning,
    this.onTap,
  });

  final String title;
  final String goalLabel;
  final int dailyCalories;
  final int durationDays;
  final int mealsPerDay;
  final String? subtitle;
  final int? proteinGrams;
  final int? carbGrams;
  final int? fatGrams;
  final List<String> tags;
  final String? difficultyLabel;
  final bool isActive;
  final String activeLabel;
  final int? currentDayIndex;
  final String? durationLabel;
  final String? mealsLabel;
  final String proteinLabel;
  final String carbLabel;
  final String fatLabel;
  final String kcalUnit;
  final String gramUnit;
  final SemanticColor tone;
  final SemanticColor difficultyTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;
    final trimmedTitle = title.trim();
    final trimmedGoal = goalLabel.trim();
    final trimmedSubtitle = subtitle?.trim();
    final trimmedDifficulty = difficultyLabel?.trim();
    final visibleTags = tags
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList(growable: false);
    final macroWidgets = <Widget>[
      if (proteinGrams != null)
        _MacroStat(
          label: proteinLabel,
          value: '$proteinGrams $gramUnit',
          tone: SemanticColor.info,
        ),
      if (carbGrams != null)
        _MacroStat(
          label: carbLabel,
          value: '$carbGrams $gramUnit',
          tone: SemanticColor.warning,
        ),
      if (fatGrams != null)
        _MacroStat(
          label: fatLabel,
          value: '$fatGrams $gramUnit',
          tone: SemanticColor.primary,
        ),
    ];
    final hasChips =
        trimmedGoal.isNotEmpty ||
        visibleTags.isNotEmpty ||
        (trimmedDifficulty != null && trimmedDifficulty.isNotEmpty);
    final durationText = _resolveDurationText();
    final trimmedMeals = mealsLabel?.trim();
    final mealsText = trimmedMeals != null && trimmedMeals.isNotEmpty
        ? trimmedMeals
        : _plural(mealsPerDay, 'meal/day', 'meals/day');

    final card = FCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlanBadge(tone: tone),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              trimmedTitle,
                              style: typography.body.lg.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isActive) ...[
                            const SizedBox(width: Spacing.sm),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Spacing.sm,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: SemanticColor.success.muted(context),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: SemanticColor.success.border(context),
                                ),
                              ),
                              child: Text(
                                activeLabel,
                                style: typography.body.xs.copyWith(
                                  color: SemanticColor.success.solid(context),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (trimmedSubtitle != null &&
                          trimmedSubtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          trimmedSubtitle,
                          style: typography.body.sm.copyWith(
                            color: neutral.solid(context),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: Spacing.xs),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: neutral.solid(context),
                    ),
                  ),
                ],
              ],
            ),
            if (hasChips) ...[
              const SizedBox(height: Spacing.md),
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (trimmedGoal.isNotEmpty)
                    _LabelChip(
                      label: trimmedGoal,
                      tone: tone,
                      icon: Icons.flag_rounded,
                    ),
                  for (final tag in visibleTags)
                    _LabelChip(label: tag, tone: neutral),
                  if (trimmedDifficulty != null && trimmedDifficulty.isNotEmpty)
                    _LabelChip(
                      label: trimmedDifficulty,
                      tone: difficultyTone,
                      icon: Icons.signal_cellular_alt_rounded,
                    ),
                ],
              ),
            ],
            if (macroWidgets.isNotEmpty) ...[
              const SizedBox(height: Spacing.md),
              Row(
                children: [
                  for (var i = 0; i < macroWidgets.length; i++) ...[
                    if (i > 0) const SizedBox(width: Spacing.sm),
                    Expanded(child: macroWidgets[i]),
                  ],
                ],
              ),
            ],
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                _InfoPill(
                  icon: Icons.local_fire_department_outlined,
                  label: '$dailyCalories $kcalUnit',
                  tone: tone,
                ),
                _InfoPill(
                  icon: Icons.calendar_month_outlined,
                  label: durationText,
                  tone: tone,
                ),
                _InfoPill(
                  icon: Icons.restaurant_outlined,
                  label: mealsText,
                  tone: tone,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      ),
    );
  }

  String _resolveDurationText() {
    final custom = durationLabel?.trim();
    if (custom != null && custom.isNotEmpty) return custom;
    final day = currentDayIndex;
    if (day != null) return 'Day $day/$durationDays';
    if (durationDays >= 7) {
      final weeks = (durationDays / 7).round();
      return _plural(weeks, 'week', 'weeks');
    }
    return _plural(durationDays, 'day', 'days');
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.tone});

  final SemanticColor tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.muted(context),
        shape: BoxShape.circle,
        border: Border.all(color: tone.border(context)),
      ),
      child: Icon(
        Icons.menu_book_rounded,
        color: tone.solid(context),
        size: 22,
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.label, required this.tone, this.icon});

  final String label;
  final SemanticColor tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final glyph = icon;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: tone.muted(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.border(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            Icon(glyph, size: 14, color: tone.solid(context)),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: typography.body.xs.copyWith(
                color: tone.solid(context),
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final SemanticColor tone;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    const neutral = SemanticColor.neutral;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: tone.subtle(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: typography.body.xs.copyWith(color: neutral.solid(context)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: typography.body.sm.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final SemanticColor tone;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: tone.subtle(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.border(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: tone.solid(context)),
          const SizedBox(width: Spacing.xs),
          Flexible(
            child: Text(
              label,
              style: typography.body.xs.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

String _plural(int count, String singular, String plural) =>
    '$count ${count == 1 ? singular : plural}';
