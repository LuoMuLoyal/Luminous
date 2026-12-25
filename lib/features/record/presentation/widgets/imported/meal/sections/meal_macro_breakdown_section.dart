import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_macro_breakdown_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.macro_breakdown` component.
///
/// Shows the first analyzed meal of the selected day that carries structured
/// macros from Lucent meal analysis (issue #91).
class MealMacroBreakdownSection extends ConsumerWidget {
  const MealMacroBreakdownSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyses =
        ref.watch(importedDayMealAnalysesProvider).asData?.value ?? const [];
    for (final analysis in analyses) {
      final macros = analysis.macros;
      if (macros == null || macros.isEmpty) continue;
      final l10n = context.l10n;
      final slices = <MealMacroSlice>[
        if (macros.carbsG != null)
          MealMacroSlice(
            label: l10n.recordMealMacroCarbs,
            grams: macros.carbsG!,
            tone: SemanticColor.warning,
          ),
        if (macros.proteinG != null)
          MealMacroSlice(
            label: l10n.recordMealMacroProtein,
            grams: macros.proteinG!,
            tone: SemanticColor.info,
          ),
        if (macros.fatG != null)
          MealMacroSlice(
            label: l10n.recordMealMacroFat,
            grams: macros.fatG!,
            tone: SemanticColor.primary,
          ),
        if (macros.fiberG != null)
          MealMacroSlice(
            label: l10n.recordMealMacroFiber,
            grams: macros.fiberG!,
            tone: SemanticColor.success,
          ),
      ];
      final range = analysis.calorieRange;
      final calories = range == null
          ? 0
          : ((range.min + range.max) / 2).round();
      final dishName = analysis.dishes.isEmpty
          ? null
          : analysis.dishes.first.name.trim();
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: MealMacroBreakdownCard(
          key: const Key('meal-macro-card'),
          foodName: dishName == null || dishName.isEmpty
              ? l10n.recordMealMacroTitle
              : dishName,
          calories: calories,
          slices: slices,
          healthLabel: l10n.recordMealMacroHealth,
          centerLabel: l10n.recordMealMacroTotal,
          tipsTitle: l10n.recordMealMacroTips,
          emptyLabel: l10n.recordMealMacroEmpty,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
