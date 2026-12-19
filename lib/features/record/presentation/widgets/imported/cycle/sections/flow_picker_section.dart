import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_chips.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/models/cycle_event.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.flow_picker`.
///
/// Reflects the flow logged on the newest period event and writes selections
/// through `/api/v1/cycle` (creating today's period event when none exists).
/// A failed write restores the previous selection and reports the failure.
class CycleFlowPickerSection extends ConsumerStatefulWidget {
  const CycleFlowPickerSection({super.key});

  @override
  ConsumerState<CycleFlowPickerSection> createState() =>
      _CycleFlowPickerSectionState();
}

class _CycleFlowPickerSectionState
    extends ConsumerState<CycleFlowPickerSection> {
  PeriodFlow? _optimistic;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final entries = ref.watch(importedCycleEventsProvider(month)).asData?.value;
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    CycleEntry? latestPeriod;
    for (final entry in entries) {
      if (entry.type == CycleEntryType.period && entry.flow != null) {
        latestPeriod = entry;
      }
    }
    final selected =
        _optimistic ??
        (latestPeriod == null ? null : _periodFlow(latestPeriod.flow!));
    if (selected == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CycleFlowPicker(
        key: const Key('cycle-flow-picker'),
        selected: selected,
        title: l10n.recordCycleFlowTitle,
        labelBuilder: (flow) => switch (flow) {
          PeriodFlow.noFlow => l10n.recordCycleFlowNone,
          PeriodFlow.light => l10n.recordCycleFlowLight,
          PeriodFlow.medium => l10n.recordCycleFlowMedium,
          PeriodFlow.heavy => l10n.recordCycleFlowHeavy,
        },
        onChanged: _saving
            ? null
            : (next) => unawaited(_save(month, latestPeriod, selected, next)),
      ),
    );
  }

  Future<void> _save(
    DateTime month,
    CycleEntry? existing,
    PeriodFlow previous,
    PeriodFlow next,
  ) async {
    setState(() {
      _optimistic = next;
      _saving = true;
    });
    final repository = ref.read(cycleRepositoryProvider);
    final flow = _cycleFlow(next);
    final result = existing == null
        ? repository.createCycle(
            CreateCycleInput(
              date: DateTime(
                clock.now().year,
                clock.now().month,
                clock.now().day,
              ),
              type: CycleEntryType.period,
              flow: flow,
            ),
          )
        : repository.updateCycle(
            existing.id,
            UpdateCycleInput(
              date: existing.date,
              type: existing.type,
              flow: flow,
              symptoms: existing.symptoms,
              predicted: existing.predicted,
              uncertain: existing.uncertain,
            ),
          );
    final either = await result.run();
    if (!mounted) return;
    final failure = either.fold((failure) => failure, (_) => null);
    if (failure != null) {
      setState(() {
        _optimistic = previous;
        _saving = false;
      });
      final l10n = AppLocalizations.of(context)!;
      await Toast.show(context, l10n.recordCycleSaveFailed);
      return;
    }
    setState(() {
      _optimistic = null;
      _saving = false;
    });
    ref.invalidate(importedCycleEventsProvider(month));
  }

  static PeriodFlow _periodFlow(CycleFlow flow) => switch (flow) {
    CycleFlow.none => PeriodFlow.noFlow,
    CycleFlow.light => PeriodFlow.light,
    CycleFlow.medium => PeriodFlow.medium,
    CycleFlow.heavy => PeriodFlow.heavy,
  };

  static CycleFlow _cycleFlow(PeriodFlow flow) => switch (flow) {
    PeriodFlow.noFlow => CycleFlow.none,
    PeriodFlow.light => CycleFlow.light,
    PeriodFlow.medium => CycleFlow.medium,
    PeriodFlow.heavy => CycleFlow.heavy,
  };
}
