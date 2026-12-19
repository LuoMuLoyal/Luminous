import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/biomarker_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `lab.biomarker_card` component.
///
/// Picks the first trend series whose latest reading carries a numeric
/// reference range; readings without both bounds are skipped rather than
/// showing a guessed status.
class LabBiomarkerSection extends ConsumerWidget {
  const LabBiomarkerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trends = ref.watch(importedLabTrendsProvider).asData?.value;
    if (trends == null || trends.series.isEmpty) {
      return const SizedBox.shrink();
    }
    for (final series in trends.series) {
      final biomarker = biomarkerFromTrend(series);
      if (biomarker == null) continue;
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: BiomarkerCard(
          key: const Key('lab-biomarker-card'),
          biomarker: biomarker,
          actionHint: null,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
