import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/utils/meal_analysis_payload.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_macro_breakdown_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `meal.macro_breakdown` component.
///
/// Shows the first analyzed meal of the selected day that carries structured
/// macros from Lucent meal analysis (issue #91).
class MealMacroBreakdownSection extends ConsumerWidget {
  const MealMacroBreakdownSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(importedDayRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    for (final record in records) {
      if (record.kind != DailyRecordKind.meal) continue;
      final analysis = parseMealAnalysisViewData(record.payload);
      final macros = analysis?.macros;
      if (analysis == null || macros == null || macros.isEmpty) continue;
      final l10n = AppLocalizations.of(context)!;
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
      final title = record.title?.trim();
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: MealMacroBreakdownCard(
          key: const Key('meal-macro-card'),
          foodName: title == null || title.isEmpty
              ? l10n.recordMealMacroTitle
              : title,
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
