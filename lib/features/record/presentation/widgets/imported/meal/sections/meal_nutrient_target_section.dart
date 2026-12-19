import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/nutrition/goal_calculator.dart';
import 'package:luminous/features/record/domain/nutrition/goal_models.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_payload.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_nutrient_target_bars.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.nutrient_target_bars` component.
///
/// Sums today's structured meal macros against a maintenance target computed
/// from the health profile with the ported qtuwn [GoalCalculator]. Skips when
/// profile fields or macros are unavailable (never invents a target).
class MealNutrientTargetSection extends ConsumerWidget {
  const MealNutrientTargetSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(healthContextSnapshotProvider).asData?.value;
    final profile = snapshot?.profile;
    final age = snapshot?.summary.age;
    final weightKg = profile?.weightKg;
    final heightCm = profile?.heightCm;
    if (profile == null ||
        age == null ||
        age <= 0 ||
        weightKg == null ||
        weightKg <= 0 ||
        heightCm == null ||
        heightCm <= 0) {
      return const SizedBox.shrink();
    }
    final gender = switch (profile.sexAtBirth?.toLowerCase()) {
      'male' => Gender.male,
      'female' => Gender.female,
      _ => null,
    };
    if (gender == null) return const SizedBox.shrink();

    final records =
        ref.watch(importedDayRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    var carbs = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    var hasMacros = false;
    for (final record in records) {
      if (record.kind != DailyRecordKind.meal) continue;
      final macros = parseMealAnalysisViewData(record.payload)?.macros;
      if (macros == null || macros.isEmpty) continue;
      hasMacros = true;
      carbs += macros.carbsG ?? 0;
      protein += macros.proteinG ?? 0;
      fat += macros.fatG ?? 0;
    }
    if (!hasMacros) return const SizedBox.shrink();

    final result = GoalCalculator.calculate(
      goalInputs: GoalInputs(
        goalType: GoalType.maintain,
        gender: gender,
        activityLevel: _activityLevel(profile.activityLevel),
      ),
      bmrInputs: BmrInputs(
        weightKg: weightKg,
        heightCm: heightCm.round(),
        age: age,
        gender: gender,
      ),
      currentWeightKg: weightKg,
      heightCm: heightCm.round(),
    );
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: MealNutrientTargetBars(
        key: const Key('meal-nutrient-target-card'),
        title: l10n.recordMealNutrientTargetsTitle,
        carbs: carbs,
        proteins: protein,
        fats: fat,
        carbsMaxGram: result.carbGrams.toDouble(),
        proteinsMaxGram: result.proteinGrams.toDouble(),
        fatsMaxGram: result.fatGrams.toDouble(),
        carbsLabel: l10n.recordMealMacroCarbs,
        proteinsLabel: l10n.recordMealMacroProtein,
        fatsLabel: l10n.recordMealMacroFat,
      ),
    );
  }

  static ActivityLevel _activityLevel(String? raw) {
    return switch (raw) {
      'lightlyActive' => ActivityLevel.lightlyActive,
      'moderatelyActive' => ActivityLevel.moderatelyActive,
      'veryActive' => ActivityLevel.veryActive,
      'extraActive' => ActivityLevel.extraActive,
      _ => ActivityLevel.sedentary,
    };
  }
}
