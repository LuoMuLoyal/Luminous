import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_chips.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.symptom_chips`.
///
/// Shows the symptoms logged on the newest cycle event that has symptoms.
/// An empty result hides the section instead of showing a fabricated list.
class CycleSymptomChipsSection extends ConsumerWidget {
  const CycleSymptomChipsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final entries = ref
        .watch(importedCycleEventsProvider(DateTime(now.year, now.month)))
        .asData
        ?.value;
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    List<String> selected = const <String>[];
    for (final entry in entries) {
      if (entry.type == CycleEntryType.symptoms && entry.symptoms.isNotEmpty) {
        selected = entry.symptoms;
      }
    }
    if (selected.isEmpty) return const SizedBox.shrink();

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
            symptoms: selected,
            selected: selected,
          ),
        ],
      ),
    );
  }
}
