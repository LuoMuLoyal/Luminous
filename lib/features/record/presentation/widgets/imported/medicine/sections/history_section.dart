import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/dose_history_calendar.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `dose.history_calendar`.
///
/// Reads the monthly aggregated dose history from `/api/v1/meds/history` and
/// maps it onto the vendored calendar; month arrows fetch the adjacent month.
class DoseHistoryCalendarSection extends ConsumerStatefulWidget {
  const DoseHistoryCalendarSection({super.key});

  @override
  ConsumerState<DoseHistoryCalendarSection> createState() =>
      _DoseHistoryCalendarSectionState();
}

class _DoseHistoryCalendarSectionState
    extends ConsumerState<DoseHistoryCalendarSection> {
  DateTime _month = _monthOf(DateTime.now());

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  @override
  Widget build(BuildContext context) {
    final history = ref
        .watch(importedDoseHistoryProvider(_month))
        .asData
        ?.value;
    if (history == null || history.days.isEmpty) {
      return const SizedBox.shrink();
    }
    final monthHistory = _mapMonth(history);
    final l10n = AppLocalizations.of(context)!;
    final typography = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recordDoseHistoryTitle,
            style: typography.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          DoseHistoryCalendar(
            key: const Key('dose-history-calendar'),
            history: monthHistory,
            onMonthChanged: (month) => setState(() => _month = _monthOf(month)),
            previousMonthTooltip: l10n.recordDoseHistoryPreviousMonth,
            nextMonthTooltip: l10n.recordDoseHistoryNextMonth,
            weekdayLabels: [
              l10n.recordDoseHistoryMon,
              l10n.recordDoseHistoryTue,
              l10n.recordDoseHistoryWed,
              l10n.recordDoseHistoryThu,
              l10n.recordDoseHistoryFri,
              l10n.recordDoseHistorySat,
              l10n.recordDoseHistorySun,
            ],
            takenLabel: l10n.recordDoseHistoryTaken,
            missedLabel: l10n.recordDoseHistoryMissed,
            skippedLabel: l10n.recordDoseHistorySkipped,
            upcomingLabel: l10n.recordDoseHistoryUpcoming,
          ),
        ],
      ),
    );
  }

  MonthHistory _mapMonth(DoseHistoryData data) {
    final days = data.days
        .map(
          (day) => DayHistory(
            date: day.date,
            entries: const <DoseEntry>[],
            status: _statusFor(day),
            takenCount: day.taken,
            skippedCount: day.skipped,
            missedCount: day.missed,
          ),
        )
        .toList(growable: false);
    return MonthHistory(
      month: data.month,
      days: days,
      takenCount: data.totals.taken,
      skippedCount: data.totals.skipped,
      missedCount: data.totals.missed,
      adherence: data.adherence,
    );
  }

  static DayHistoryStatus _statusFor(DoseHistoryDay day) {
    if (day.taken > 0) return DayHistoryStatus.taken;
    if (day.skipped > 0) return DayHistoryStatus.skipped;
    if (day.missed > 0) return DayHistoryStatus.missed;
    if (day.planned > 0) return DayHistoryStatus.upcoming;
    return DayHistoryStatus.none;
  }
}
