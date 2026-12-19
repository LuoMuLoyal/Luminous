import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/presentation/providers/imported/plan.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/editors/plan_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_plan_summary_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.plan_summary` component.
///
/// Reads the user's active plan from Lucent `/api/v1/plans`; tapping the card
/// edits it, while an empty state offers creating the first plan.
class MealPlanSummarySection extends ConsumerWidget {
  const MealPlanSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(activeMealPlanProvider);
    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (plan) => plan == null
          ? _EmptyPlanCard(onCreate: () => showPlanEditorSheet(context))
          : _PlanCard(plan: plan),
    );
  }
}

class _EmptyPlanCard extends StatelessWidget {
  const _EmptyPlanCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: FCard(
        key: const Key('meal-plan-empty-card'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recordPlanEmptyTitle,
                style: context.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.recordPlanEmptyBody,
                style: context.theme.typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
              const SizedBox(height: Spacing.md),
              ImportedTouchTarget(
                child: FButton(
                  key: const Key('meal-plan-create-button'),
                  onPress: onCreate,
                  child: Text(
                    l10n.recordPlanNewAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final MealPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MealPlanSummaryCard(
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
            onTap: () => showPlanEditorSheet(context, initial: plan),
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              ImportedTouchTarget(
                child: FButton(
                  key: const Key('meal-plan-edit-button'),
                  variant: FButtonVariant.outline,
                  onPress: () => showPlanEditorSheet(context, initial: plan),
                  child: Text(
                    l10n.recordPlanEditAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              ImportedTouchTarget(
                child: FButton(
                  key: const Key('meal-plan-new-button'),
                  variant: FButtonVariant.ghost,
                  onPress: () => showPlanEditorSheet(context),
                  child: Text(
                    l10n.recordPlanNewAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
