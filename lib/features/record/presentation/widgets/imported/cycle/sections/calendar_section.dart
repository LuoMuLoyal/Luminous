import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_calendar.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.calendar`.
///
/// Reads user-private cycle events from `/api/v1/cycle` for the visible month
/// (plus grid padding) and projects them onto the vendored calendar model.
class CycleCalendarSection extends ConsumerStatefulWidget {
  const CycleCalendarSection({super.key});

  @override
  ConsumerState<CycleCalendarSection> createState() =>
      _CycleCalendarSectionState();
}

class _CycleCalendarSectionState extends ConsumerState<CycleCalendarSection> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final month = DateTime(_focusedDay.year, _focusedDay.month);
    final entries = ref.watch(importedCycleEventsProvider(month)).asData?.value;
    if (entries == null || entries.isEmpty) {
      return const SizedBox.shrink();
    }
    final events = entries.map(_mapEntry).toList(growable: false);

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CycleCalendar(
        key: const Key('cycle-calendar'),
        cycleEvents: events,
        selectedDate: _selectedDay,
        focusedDay: _focusedDay,
        onDaySelected: (selected, focused) {
          setState(() {
            _selectedDay = selected;
            _focusedDay = focused;
          });
        },
        onPageChanged: (focused) {
          setState(() => _focusedDay = focused);
        },
      ),
    );
  }

  static CycleEvent _mapEntry(CycleEntry entry) {
    final type = switch (entry.type) {
      CycleEntryType.period => CycleEventType.period,
      CycleEntryType.symptoms => CycleEventType.symptoms,
      CycleEntryType.intimacy => CycleEventType.intimacy,
      CycleEntryType.fertile => CycleEventType.fertile,
    };
    final additionalData = switch (entry.type) {
      CycleEntryType.period => _flowName(entry.flow),
      CycleEntryType.symptoms => entry.symptoms.join(kCycleSymptomSeparator),
      CycleEntryType.intimacy || CycleEntryType.fertile => null,
    };
    return CycleEvent(
      id: entry.id,
      date: entry.date,
      type: type,
      additionalData: additionalData,
      isPrediction: entry.predicted,
      isUncertainPrediction: entry.uncertain,
    );
  }

  static String? _flowName(CycleFlow? flow) => switch (flow) {
    CycleFlow.none => PeriodFlow.noFlow.title,
    CycleFlow.light => PeriodFlow.light.title,
    CycleFlow.medium => PeriodFlow.medium.title,
    CycleFlow.heavy => PeriodFlow.heavy.title,
    null => null,
  };
}
