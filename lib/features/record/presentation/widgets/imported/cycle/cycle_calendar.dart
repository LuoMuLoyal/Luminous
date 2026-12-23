// Vendored from photosunthesis/awesome-period-tracker (BSD 3-Clause License).
// Source: lib/ui/features/home/widgets/calendar.dart
// Commit: 25a8692
// (https://github.com/photosunthesis/awesome-period-tracker/commit/25a8692)
// Copyright (c) 2025 Sun Adriann Envidiado
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Adapted for Luminous: GetIt/Cubit/AppColors/collection extensions removed;
// explicit CycleEvent/CycleEventType models live in models/cycle_event.dart;
// static AppColors replaced with Luminous SemanticColor tokens; Material
// import switched to material_ui; dates/callbacks are controlled props. Uses
// the existing table_calendar dependency. Calendar cell behaviour preserved.
// table_calendar is compiled against Flutter's framework material widgets,
// while Luminous renders with material_ui. Its header buttons use the
// framework InkWell, which asserts without a framework Material ancestor, so
// this single shim type is imported (aliased) to wrap the calendar.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework;
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import 'models/cycle_event.dart';

export 'models/cycle_event.dart';

/// Cycle calendar backed by `table_calendar`.
///
/// Controlled widget: [cycleEvents] marks period/fertile days and intimacy
/// hearts, [selectedDate] drives the selected cell, and day taps are reported
/// through [onDaySelected].
class CycleCalendar extends StatelessWidget {
  const CycleCalendar({
    super.key,
    required this.cycleEvents,
    required this.selectedDate,
    this.onDaySelected,
    this.focusedDay,
    this.firstDay,
    this.lastDay,
    this.today,
    this.onPageChanged,
    this.pageAnimationEnabled = false,
    this.availableGestures = AvailableGestures.horizontalSwipe,
  });

  final List<CycleEvent> cycleEvents;
  final DateTime selectedDate;
  final void Function(DateTime selectedDay, DateTime focusedDay)? onDaySelected;

  /// Day shown when the calendar first builds; defaults to [selectedDate].
  final DateTime? focusedDay;
  final DateTime? firstDay;
  final DateTime? lastDay;

  /// Injectable "today" for deterministic tests; defaults to now.
  final DateTime? today;
  final void Function(DateTime focusedDay)? onPageChanged;
  final bool pageAnimationEnabled;
  final AvailableGestures availableGestures;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final now = today ?? DateTime.now();
    final focused = focusedDay ?? selectedDate;

    // table_calendar is built against Flutter's framework Material widgets,
    // while the host renders with material_ui. Its header buttons use the
    // framework InkWell, which asserts unless a framework Material ancestor is
    // present inside the nearest LookupBoundary.
    return framework.Material(
      type: framework.MaterialType.transparency,
      child: TableCalendar<CycleEvent>(
        key: ValueKey<List<CycleEvent>>(cycleEvents),
        firstDay: firstDay ?? DateTime(now.year - 10),
        lastDay: lastDay ?? DateTime(now.year + 10, 12, 31),
        focusedDay: focused,
        currentDay: now,
        eventLoader: _eventsForDay,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: typography.body.md.copyWith(
            color: colors.foreground,
            fontWeight: FontWeight.w600,
          ),
          leftChevronIcon: Icon(
            Icons.chevron_left_rounded,
            size: 32,
            color: colors.mutedForeground,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right_rounded,
            size: 32,
            color: colors.mutedForeground,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: typography.body.xs2.copyWith(
            color: colors.mutedForeground,
          ),
          weekendStyle: typography.body.xs2.copyWith(
            color: colors.mutedForeground,
          ),
        ),
        calendarStyle: CalendarStyle(
          defaultTextStyle: typography.body.xs.copyWith(
            color: colors.foreground,
          ),
          weekendTextStyle: typography.body.xs.copyWith(
            color: colors.foreground,
          ),
          outsideTextStyle: typography.body.xs.copyWith(
            color: colors.mutedForeground,
          ),
          disabledTextStyle: typography.body.xs.copyWith(
            color: colors.mutedForeground.withValues(alpha: 0.5),
          ),
        ),
        onDaySelected: onDaySelected,
        onPageChanged: onPageChanged,
        selectedDayPredicate: (day) => _isSameDay(selectedDate, day),
        calendarBuilders: CalendarBuilders<CycleEvent>(
          markerBuilder: _markerBuilder,
          todayBuilder: _todayBuilder,
          selectedBuilder: _selectedBuilder,
          defaultBuilder: _defaultBuilder,
          outsideBuilder: _defaultBuilder,
        ),
        availableCalendarFormats: const {CalendarFormat.month: ''},
        pageAnimationEnabled: pageAnimationEnabled,
        availableGestures: availableGestures,
      ),
    );
  }

  Widget? _markerBuilder(
    BuildContext context,
    DateTime date,
    List<CycleEvent> events,
  ) {
    if (events.any((e) => e.type == CycleEventType.intimacy)) {
      final useLightColor = events.any(
        (e) => e.type == CycleEventType.period && _isSameDay(e.date, date),
      );
      final scheme = Theme.of(context).colorScheme;
      return Positioned.fill(
        top: 22,
        child: Icon(
          Icons.favorite,
          color: useLightColor ? scheme.primaryContainer : scheme.error,
          size: 8,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget? _todayBuilder(
    BuildContext context,
    DateTime date,
    DateTime focusedDay,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isTodayFocused = _isSameDay(date, focusedDay);
    final events = _eventsForDay(date);
    final event = _firstPrimaryEvent(events);
    final eventColor = event?.type.tone.solid(context);
    final borderColor = isTodayFocused
        ? (eventColor == null
              ? scheme.shadow.withValues(alpha: 0.35)
              : _darken(eventColor, 0.1))
        : Colors.transparent;

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2.3),
      ),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: event == null || eventColor == null
              ? Colors.transparent
              : eventColor.withValues(alpha: event.isPrediction ? 0.35 : 1.0),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          date.day.toString(),
          style: TextStyle(
            color: event == null
                ? null
                : event.isPrediction
                ? _darken(eventColor!, 0.4)
                : scheme.surface,
          ),
        ),
      ),
    );
  }

  Widget? _selectedBuilder(
    BuildContext context,
    DateTime date,
    DateTime focusedDay,
  ) {
    final events = _eventsForDay(date);

    // If the selected day is today, return a "today" widget.
    if ((_isSameDay(selectedDate, focusedDay) && _isToday(date)) ||
        events.isNotEmpty) {
      return _todayBuilder(context, date, focusedDay);
    }

    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.shadow.withValues(alpha: 0.35),
          width: 2.3,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        alignment: Alignment.center,
        child: Text(date.day.toString()),
      ),
    );
  }

  Widget? _defaultBuilder(
    BuildContext context,
    DateTime date,
    DateTime focusedDay,
  ) {
    final events = _eventsForDay(date);

    if (events.isEmpty) return null;

    final event = _firstPrimaryEvent(events);

    if (event == null) return null;

    final scheme = Theme.of(context).colorScheme;
    final eventColor = event.type.tone.solid(context);
    final isOutside = !_isSameMonth(date, focusedDay);

    return Container(
      margin: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: isOutside
            ? scheme.shadow.withValues(alpha: 0.04)
            : eventColor.withValues(
                alpha: event.isUncertainPrediction
                    ? 0.12
                    : event.isPrediction
                    ? 0.35
                    : 1.0,
              ),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        date.day.toString(),
        style: TextStyle(
          color: isOutside
              ? scheme.shadow.withValues(alpha: 0.47)
              : event.isPrediction
              ? _darken(eventColor, event.isUncertainPrediction ? 0.5 : 0.4)
              : scheme.surface,
        ),
      ),
    );
  }

  List<CycleEvent> _eventsForDay(DateTime day) {
    return cycleEvents.where((event) {
      final eventDate = DateTime.utc(
        event.date.year,
        event.date.month,
        event.date.day,
      );
      return eventDate.isAtSameMomentAs(day);
    }).toList();
  }

  CycleEvent? _firstPrimaryEvent(List<CycleEvent> events) {
    for (final event in events) {
      if (event.type == CycleEventType.period ||
          event.type == CycleEventType.fertile) {
        return event;
      }
    }
    return null;
  }

  bool _isToday(DateTime date) => _isSameDay(date, today ?? DateTime.now());
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

Color _darken(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}
