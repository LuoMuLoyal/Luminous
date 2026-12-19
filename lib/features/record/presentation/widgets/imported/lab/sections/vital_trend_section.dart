import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/labs.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/mapping.dart';
import 'package:luminous/features/record/presentation/widgets/imported/vitals/vital_trend_chart.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `vitals.trend_chart` component.
///
/// Uses lab trend series whose marker name maps to a known vital type; an
/// unknown marker stays hidden rather than pretending to be heart rate.
class LabVitalTrendSection extends ConsumerWidget {
  const LabVitalTrendSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trends = ref.watch(importedLabTrendsProvider).asData?.value;
    if (trends == null || trends.series.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    for (final series in trends.series) {
      if (!series.name.toLowerCase().contains('blood pressure') &&
          !series.name.toLowerCase().contains('heart') &&
          !series.name.toLowerCase().contains('pulse') &&
          !series.name.toLowerCase().contains('oxygen') &&
          !series.name.toLowerCase().contains('spo2') &&
          !series.name.toLowerCase().contains('temperature') &&
          !series.name.toLowerCase().contains('weight') &&
          !series.name.toLowerCase().contains('glucose')) {
        continue;
      }
      final mapped = vitalTrendFromLab(series);
      if (mapped == null) continue;
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: VitalTrendChart(
          key: const Key('lab-vital-trend-chart'),
          measurements: mapped.measurements,
          vitalType: mapped.type,
          dates: mapped.dates,
          showStatistics: true,
          systolicLabel: l10n.recordVitalSystolic,
          diastolicLabel: l10n.recordVitalDiastolic,
          emptyLabel: l10n.recordLabTimelineEmpty,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
