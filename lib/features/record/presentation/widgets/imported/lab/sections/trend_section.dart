import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/cura_trend_chart.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `lab.trend_band` component.
///
/// Renders the first lab marker with at least two numeric readings. Series
/// with fewer points are skipped — a trend needs a comparison.
class LabTrendSection extends ConsumerWidget {
  const LabTrendSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trends = ref.watch(importedLabTrendsProvider).asData?.value;
    if (trends == null || trends.series.isEmpty) {
      return const SizedBox.shrink();
    }

    CuraTrendSeries? selected;
    for (final series in trends.series) {
      final mapped = curaTrendFromLab(series);
      if (mapped != null) {
        selected = mapped;
        break;
      }
    }
    if (selected == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CuraTrendCard(
        key: const Key('lab-trend-card'),
        series: selected,
        readingsSuffix: l10n.recordLabTrendReadings,
      ),
    );
  }
}
