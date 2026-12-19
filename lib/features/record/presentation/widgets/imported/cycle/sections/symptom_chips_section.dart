import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_chips.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.symptom_chips`.
///
/// Shows the symptoms logged on the newest symptom event and writes toggles
/// back through `/api/v1/cycle` (updating that event, or creating today's when
/// none exists). A failed write rolls the chips back and reports the failure.
class CycleSymptomChipsSection extends ConsumerStatefulWidget {
  const CycleSymptomChipsSection({super.key});

  @override
  ConsumerState<CycleSymptomChipsSection> createState() =>
      _CycleSymptomChipsSectionState();
}

class _CycleSymptomChipsSectionState
    extends ConsumerState<CycleSymptomChipsSection> {
  List<String>? _optimistic;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final entries = ref.watch(importedCycleEventsProvider(month)).asData?.value;
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    CycleEntry? latestSymptomEvent;
    final available = <String>[];
    for (final entry in entries) {
      if (entry.type != CycleEntryType.symptoms) continue;
      latestSymptomEvent = entry;
      for (final symptom in entry.symptoms) {
        if (!available.contains(symptom)) available.add(symptom);
      }
    }
    if (available.isEmpty) return const SizedBox.shrink();

    final selected = _optimistic ?? latestSymptomEvent?.symptoms ?? const [];
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recordCycleSymptomsTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: Spacing.sm),
          CycleSymptomChips(
            key: const Key('cycle-symptom-chips'),
            symptoms: available,
            selected: selected,
            onChanged: _saving
                ? null
                : (next) => unawaited(
                    _save(month, latestSymptomEvent, selected, next),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(
    DateTime month,
    CycleEntry? existing,
    List<String> previous,
    List<String> next,
  ) async {
    setState(() {
      _optimistic = next;
      _saving = true;
    });
    final repository = ref.read(cycleRepositoryProvider);
    final result = existing == null
        ? repository.createCycle(
            CreateCycleInput(
              date: DateTime(
                clock.now().year,
                clock.now().month,
                clock.now().day,
              ),
              type: CycleEntryType.symptoms,
              symptoms: next,
            ),
          )
        : repository.updateCycle(
            existing.id,
            UpdateCycleInput(
              date: existing.date,
              type: existing.type,
              flow: existing.flow,
              symptoms: next,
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
}
