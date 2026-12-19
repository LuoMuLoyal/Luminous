import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_sleep_chart.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `health.sleep_chart` component.
///
/// Reads structured `payload.sleepStages` (issue #93) from the selected day's
/// sleep records; records without stages are skipped, never synthesized.
class HealthSleepChartSection extends ConsumerWidget {
  const HealthSleepChartSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(importedDayRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    final nights = <HealthSleepNight>[];
    for (final record in records) {
      if (record.kind != DailyRecordKind.sleep) continue;
      final payload = record.payload;
      if (payload == null) continue;
      final raw = payload['sleepStages'];
      if (raw is! List) continue;
      final stages = <HealthSleepStageSpan>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final stageName = item['stage'];
        final start = DateTime.tryParse(item['startAt']?.toString() ?? '');
        final end = DateTime.tryParse(item['endAt']?.toString() ?? '');
        final stage = switch (stageName) {
          'awake' => HealthSleepStage.awake,
          'rem' => HealthSleepStage.rem,
          'light' => HealthSleepStage.light,
          'deep' => HealthSleepStage.deep,
          _ => null,
        };
        if (stage == null || start == null || end == null) continue;
        if (!end.isAfter(start)) continue;
        stages.add(HealthSleepStageSpan(stage: stage, start: start, end: end));
      }
      if (stages.isEmpty) continue;
      final date = DateTime.tryParse(record.occurredAt);
      if (date == null) continue;
      nights.add(HealthSleepNight(date: date, stages: stages));
    }
    if (nights.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: FCard(
        key: const Key('health-sleep-chart-card'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recordSleepChartTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.md),
              HealthSleepChart(nights: nights, height: 240),
            ],
          ),
        ),
      ),
    );
  }
}
