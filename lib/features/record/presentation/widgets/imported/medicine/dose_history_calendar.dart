// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/features/history/presentation/history_calendar.dart
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: Riverpod month state, GoRouter navigation and l10n
// lookups replaced with controlled props (history, onMonthChanged, onDayTap,
// label overrides, injectable now/locale). medtracker AppColors/AppMotion/
// AppDate/AppIconButton replaced with host tokens, MedMotion, intl and
// IconButton; LightGlass/PressScale are the ported helpers. Grid layout and
// status styling are preserved.
import 'package:forui/forui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

import 'common/light_glass.dart';
import 'common/motion.dart';
import 'common/press_scale.dart';
import 'history/history_models.dart';

export 'history/adherence_calculator.dart';
export 'history/history_models.dart';

const _defaultWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Calendar grid and legend for one month of dose history.
///
/// Controlled widget: [history] drives the grid, [onMonthChanged] requests a
/// different month (previous/next arrows are disabled when null), and
/// [onDayTap] receives the tapped date.
class DoseHistoryCalendar extends StatelessWidget {
  const DoseHistoryCalendar({
    super.key,
    required this.history,
    this.onMonthChanged,
    this.onDayTap,
    this.now,
    this.previousMonthTooltip = 'Previous month',
    this.nextMonthTooltip = 'Next month',
    this.weekdayLabels = _defaultWeekdays,
    this.takenLabel = 'All taken',
    this.missedLabel = 'Missed dose',
    this.skippedLabel = 'Skipped dose',
    this.upcomingLabel = 'Upcoming',
    this.showLegend = true,
    this.locale,
  });

  final MonthHistory history;

  /// Called with the first day of the requested previous/next month.
  final ValueChanged<DateTime>? onMonthChanged;

  /// Called when a day cell is tapped.
  final ValueChanged<DateTime>? onDayTap;

  /// Injectable "today" for deterministic tests; defaults to now.
  final DateTime? now;

  final String previousMonthTooltip;
  final String nextMonthTooltip;

  /// Monday-first weekday abbreviations (7 entries).
  final List<String> weekdayLabels;

  final String takenLabel;
  final String missedLabel;
  final String skippedLabel;
  final String upcomingLabel;
  final bool showLegend;

  /// Locale for date formatting; defaults to the ambient locale.
  final String? locale;

  @override
  Widget build(BuildContext context) {
    final resolvedLocale =
        locale ?? Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _HistoryCalendarCard(
          history: history,
          onMonthChanged: onMonthChanged,
          onDayTap: onDayTap,
          now: now,
          previousMonthTooltip: previousMonthTooltip,
          nextMonthTooltip: nextMonthTooltip,
          weekdayLabels: weekdayLabels,
          locale: resolvedLocale,
        ),
        if (showLegend) ...<Widget>[
          const SizedBox(height: 20),
          _HistoryLegend(
            takenLabel: takenLabel,
            missedLabel: missedLabel,
            skippedLabel: skippedLabel,
            upcomingLabel: upcomingLabel,
          ),
        ],
      ],
    );
  }
}

class _HistoryCalendarCard extends StatelessWidget {
  const _HistoryCalendarCard({
    required this.history,
    required this.onMonthChanged,
    required this.onDayTap,
    required this.now,
    required this.previousMonthTooltip,
    required this.nextMonthTooltip,
    required this.weekdayLabels,
    required this.locale,
  });

  final MonthHistory history;
  final ValueChanged<DateTime>? onMonthChanged;
  final ValueChanged<DateTime>? onDayTap;
  final DateTime? now;
  final String previousMonthTooltip;
  final String nextMonthTooltip;
  final List<String> weekdayLabels;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final month = history.month;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = DateTime(month.year, month.month).weekday - 1;
    final byDay = <int, DayHistory>{
      for (final DayHistory day in history.days) day.date.day: day,
    };
    final monthFormat = DateFormat('yMMMM', locale);

    return LightGlass(
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                icon: Icon(
                  rtl ? Icons.chevron_right : Icons.chevron_left,
                  color: colors.foreground,
                ),
                tooltip: previousMonthTooltip,
                onPressed: onMonthChanged == null
                    ? null
                    : () => onMonthChanged!(
                        DateTime(month.year, month.month - 1),
                      ),
              ),
              Expanded(
                child: Text(
                  monthFormat.format(month),
                  textAlign: TextAlign.center,
                  style: typography.body.md.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  rtl ? Icons.chevron_left : Icons.chevron_right,
                  color: colors.foreground,
                ),
                tooltip: nextMonthTooltip,
                onPressed: onMonthChanged == null
                    ? null
                    : () => onMonthChanged!(
                        DateTime(month.year, month.month + 1),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (int day = 1; day <= 7; day++)
                Expanded(
                  child: Center(
                    child: Text(
                      day - 1 < weekdayLabels.length
                          ? weekdayLabels[day - 1]
                          : '',
                      style: typography.body.xs2.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSize(
            duration: MedMotion.respect(context, MedMotion.medium),
            curve: MedMotion.easeOut,
            alignment: AlignmentDirectional.topStart,
            child: AnimatedSwitcher(
              duration: MedMotion.respect(context, MedMotion.fast),
              switchInCurve: MedMotion.easeOut,
              switchOutCurve: MedMotion.easeIn,
              child: GridView.builder(
                key: ValueKey<String>('${month.year}-${month.month}'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: leading + daysInMonth,
                itemBuilder: (BuildContext context, int index) {
                  if (index < leading) return const SizedBox.shrink();
                  final int day = index - leading + 1;
                  final DateTime date = DateTime(month.year, month.month, day);
                  final DayHistory? entry = byDay[day];
                  return _CalendarDay(
                    date: date,
                    status: entry?.status ?? DayHistoryStatus.none,
                    locale: locale,
                    now: now,
                    onTap: onDayTap == null ? null : () => onDayTap!(date),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.status,
    required this.locale,
    required this.now,
    required this.onTap,
  });

  final DateTime date;
  final DayHistoryStatus status;
  final String locale;
  final DateTime? now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final todayRef = now ?? DateTime.now();
    final today =
        date.year == todayRef.year &&
        date.month == todayRef.month &&
        date.day == todayRef.day;
    final value = DateFormat('d', locale).format(date);
    final dark = Theme.of(context).brightness == Brightness.dark;
    const primary = SemanticColor.primary;
    const warning = SemanticColor.warning;
    const info = SemanticColor.info;
    const neutral = SemanticColor.neutral;
    final takenColor = primary.solid(context);
    final missedColor = warning.solid(context);
    final skippedColor = neutral.solid(context);
    final textStyle = typography.body.xs.copyWith(
      color: status == DayHistoryStatus.taken
          ? (dark ? primary.foreground(context) : colors.foreground)
          : status == DayHistoryStatus.skipped
          ? colors.mutedForeground
          : colors.foreground,
      fontWeight: today || status != DayHistoryStatus.none
          ? FontWeight.w700
          : FontWeight.w500,
    );
    Widget cell;
    if (status == DayHistoryStatus.none) {
      cell = Center(child: Text(value, style: textStyle));
    } else {
      final Color fill = switch (status) {
        DayHistoryStatus.taken => takenColor.withValues(alpha: 0.62),
        DayHistoryStatus.missed => warning.muted(context),
        DayHistoryStatus.skipped => skippedColor.withValues(alpha: 0.08),
        DayHistoryStatus.upcoming => info.muted(context),
        DayHistoryStatus.none => colors.secondary,
      };
      cell = LightGlass(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        fill: fill,
        borderStart: today
            ? primary.solid(context)
            : status == DayHistoryStatus.missed
            ? missedColor
            : null,
        child: Center(child: Text(value, style: textStyle)),
      );
    }
    return PressScale(
      scale: 0.9,
      hapticType: HapticType.select,
      onTap: onTap,
      child: Semantics(
        button: true,
        label: DateFormat('yMMMMd', locale).format(date),
        child: AnimatedSize(
          duration: MedMotion.respect(context, MedMotion.fast),
          curve: MedMotion.easeOut,
          child: SizedBox.expand(child: cell),
        ),
      ),
    );
  }
}

class _HistoryLegend extends StatelessWidget {
  const _HistoryLegend({
    required this.takenLabel,
    required this.missedLabel,
    required this.skippedLabel,
    required this.upcomingLabel,
  });

  final String takenLabel;
  final String missedLabel;
  final String skippedLabel;
  final String upcomingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final items = <(Color, String)>[
      (SemanticColor.primary.solid(context), takenLabel),
      (SemanticColor.warning.solid(context), missedLabel),
      (SemanticColor.neutral.solid(context), skippedLabel),
      (SemanticColor.info.solid(context), upcomingLabel),
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: <Widget>[
        for (final (Color color, String label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LightGlass(
                width: 11,
                height: 11,
                borderRadius: const BorderRadius.all(Radius.circular(3)),
                fill: color.withValues(alpha: 0.65),
                child: const SizedBox.shrink(),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: typography.body.xs2.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
