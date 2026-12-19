import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_calendar.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/editors/cycle_event_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.calendar`.
///
/// Reads user-private cycle events from `/api/v1/cycle` for the visible month
/// (plus grid padding), projects them onto the vendored calendar, and exposes
/// add/edit entry points for the selected day.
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
    if (entries == null) return const SizedBox.shrink();
    final events = entries.map(_mapEntry).toList(growable: false);
    final selectedEntries = entries
        .where((entry) => _sameDay(entry.date, _selectedDay))
        .toList(growable: false);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CycleCalendar(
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
              setState(() {
                _focusedDay = focused;
                _selectedDay = focused;
              });
            },
          ),
          const SizedBox(height: Spacing.md),
          if (selectedEntries.isEmpty)
            Text(
              l10n.recordCycleNoEventsHint,
              style: context.theme.typography.body.xs.copyWith(
                color: SemanticColor.neutral.solid(context),
              ),
            )
          else
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                for (final entry in selectedEntries)
                  ImportedTouchTarget(
                    child: FButton(
                      key: Key('cycle-event-${entry.id}'),
                      variant: FButtonVariant.outline,
                      onPress: () => showCycleEventEditorSheet(
                        context,
                        initialDate: _selectedDay,
                        initial: entry,
                      ),
                      child: Text(
                        _eventLabel(l10n, entry),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: Spacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ImportedTouchTarget(
              child: FButton(
                key: const Key('cycle-calendar-add-button'),
                variant: FButtonVariant.outline,
                onPress: () => showCycleEventEditorSheet(
                  context,
                  initialDate: _selectedDay,
                ),
                child: Text(
                  l10n.recordCycleAddEventAction,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _typeLabel(AppLocalizations l10n, CycleEntryType type) =>
      switch (type) {
        CycleEntryType.period => l10n.recordCycleTypePeriod,
        CycleEntryType.symptoms => l10n.recordCycleTypeSymptoms,
        CycleEntryType.intimacy => l10n.recordCycleTypeIntimacy,
        CycleEntryType.fertile => l10n.recordCycleTypeFertile,
      };

  static String _eventLabel(AppLocalizations l10n, CycleEntry entry) {
    final label = _typeLabel(l10n, entry.type);
    return entry.predicted
        ? '$label · ${l10n.recordCycleFieldPredicted}'
        : label;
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
