import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/widgets/imported/activity/sleep_summary_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `sleep.summary_card` component.
///
/// Reads valid sleep windows (`payload.startedAt` / `payload.endedAt`) from
/// the selected day and previous six nights for the vendored FITNS
/// [SleepSummaryCard] (MIT). Records without a usable window are skipped;
/// no duration or timestamp is synthesized.
class SleepSummarySection extends ConsumerWidget {
  const SleepSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(importedRecentRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    final selectedDate = ref.watch(selectedRecordDateProvider);
    final today = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final byId = <String, DailyRecordItem>{
      for (final record in records) record.id: record,
    };
    final nights = <SleepNight>[];
    for (final record in byId.values) {
      final night = _sleepNightFor(record);
      if (night != null) nights.add(night);
    }
    if (nights.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    String formatDuration(Duration duration) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      return minutes == 0
          ? l10n.recordSleepSummaryDurationHours(hours)
          : l10n.recordSleepSummaryDurationHoursMinutes(hours, minutes);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: SleepSummaryCard(
        key: const Key('sleep-summary-card'),
        nights: nights,
        today: today,
        title: l10n.recordSleepSummaryTitle,
        emptyTitle: l10n.recordSleepSummaryEmptyTitle,
        logLabel: l10n.recordSleepSummaryLogAction,
        lastNightLabel: l10n.recordSleepSummaryLastNightLabel,
        emptyHint: l10n.recordSleepSummaryEmptyHint,
        autoBadge: l10n.recordSleepSummaryAutoBadge,
        durationFormatter: formatDuration,
        averageFormatter: (average) =>
            l10n.recordSleepSummaryWeekAverage(formatDuration(average)),
        onLogTap: () => context.push('/record/create?kind=sleep'),
      ),
    );
  }

  static SleepNight? _sleepNightFor(DailyRecordItem record) {
    if (record.kind != DailyRecordKind.sleep) return null;
    final payload = record.payload;
    if (payload == null) return null;
    if (payload['sleepType'] == 'nap') return null;
    final sleptAt = DateTime.tryParse(payload['startedAt']?.toString() ?? '');
    final wokeAt = DateTime.tryParse(payload['endedAt']?.toString() ?? '');
    if (sleptAt == null || wokeAt == null || !wokeAt.isAfter(sleptAt)) {
      return null;
    }
    return SleepNight(
      sleptAt: sleptAt,
      wokeAt: wokeAt,
      auto: record.source == 'health_platform',
    );
  }
}
