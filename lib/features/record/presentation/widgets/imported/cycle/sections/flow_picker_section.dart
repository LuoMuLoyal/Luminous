import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_chips.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/models/cycle_event.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.flow_picker`.
///
/// Reflects the flow logged on the newest period event. It stays read-only in
/// this component slice; editing flow belongs to the cycle logging flow.
class CycleFlowPickerSection extends ConsumerWidget {
  const CycleFlowPickerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final entries = ref
        .watch(importedCycleEventsProvider(DateTime(now.year, now.month)))
        .asData
        ?.value;
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    PeriodFlow? selected;
    for (final entry in entries) {
      if (entry.type == CycleEntryType.period && entry.flow != null) {
        selected = _periodFlow(entry.flow!);
      }
    }
    if (selected == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CycleFlowPicker(
        key: const Key('cycle-flow-picker'),
        selected: selected,
        title: l10n.recordCycleFlowTitle,
      ),
    );
  }

  static PeriodFlow _periodFlow(CycleFlow flow) => switch (flow) {
    CycleFlow.none => PeriodFlow.noFlow,
    CycleFlow.light => PeriodFlow.light,
    CycleFlow.medium => PeriodFlow.medium,
    CycleFlow.heavy => PeriodFlow.heavy,
  };
}
