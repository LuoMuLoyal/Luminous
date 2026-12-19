import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/plan.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_plan_summary_card.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.plan_summary` component.
///
/// Reads the user's active plan from Lucent `/api/v1/plans`; no active plan
/// hides the card instead of showing a fabricated summary.
class MealPlanSummarySection extends ConsumerWidget {
  const MealPlanSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(activeMealPlanProvider).asData?.value;
    if (plan == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: MealPlanSummaryCard(
        key: const Key('meal-plan-summary-card'),
        title: plan.title,
        goalLabel: plan.goal ?? '',
        subtitle: plan.subtitle,
        dailyCalories: plan.calories,
        durationDays: plan.days,
        mealsPerDay: plan.mealsPerDay,
        proteinGrams: plan.proteinG,
        carbGrams: plan.carbsG,
        fatGrams: plan.fatG,
        tags: plan.tags,
        difficultyLabel: plan.difficulty,
        isActive: plan.active,
        activeLabel: l10n.recordPlanSummaryActive,
        currentDayIndex: plan.day,
        durationLabel: l10n.recordPlanSummaryDuration(plan.days),
        mealsLabel: l10n.recordPlanSummaryMealsPerDay(plan.mealsPerDay),
        proteinLabel: l10n.recordMealMacroProtein,
        carbLabel: l10n.recordMealMacroCarbs,
        fatLabel: l10n.recordMealMacroFat,
        kcalUnit: l10n.recordPlanSummaryKcalUnit,
        gramUnit: l10n.recordPlanSummaryGramUnit,
      ),
    );
  }
}
