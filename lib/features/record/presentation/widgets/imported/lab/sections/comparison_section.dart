import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/comparison_table.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `lab.comparison_table` component.
class LabComparisonSection extends ConsumerWidget {
  const LabComparisonSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trends = ref.watch(importedLabTrendsProvider).asData?.value;
    if (trends == null || trends.series.isEmpty) {
      return const SizedBox.shrink();
    }
    for (final series in trends.series) {
      final comparison = comparisonFromTrend(series);
      if (comparison == null) continue;
      final l10n = AppLocalizations.of(context)!;
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: ComparisonTable(
          key: const Key('lab-comparison-table'),
          comparison: comparison,
          reportLabel: l10n.recordLabComparisonReport,
          valueLabel: l10n.recordLabComparisonValue,
          changeLabel: l10n.recordLabComparisonChange,
          statusLabel: l10n.recordLabComparisonStatus,
          normalLabel: l10n.recordLabComparisonNormal,
          highLabel: l10n.recordLabComparisonHigh,
          lowLabel: l10n.recordLabComparisonLow,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
