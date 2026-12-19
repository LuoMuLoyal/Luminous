import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/taper_timeline.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `dose.taper_timeline`.
///
/// Finds the first medicine with a configured taper plan in `/api/v1/meds`
/// and renders its dated phases. No taper hides the component.
class TaperTimelineSection extends ConsumerWidget {
  const TaperTimelineSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taper = ref.watch(importedFirstTaperProvider).asData?.value;
    if (taper == null || taper.phases.isEmpty) {
      return const SizedBox.shrink();
    }
    final stock = ref.watch(importedMedStockProvider).asData?.value;
    String name = taper.medId;
    if (stock != null) {
      for (final item in stock.items) {
        if (item.medId == taper.medId) {
          name = item.name;
          break;
        }
      }
    }
    final now = DateTime.now();
    final start = taper.startDate ?? taper.phases.first.startDate ?? now;
    final medication = Medication(
      id: int.tryParse(taper.medId),
      name: name,
      startDate: start,
      status: MedicationStatus.active,
      scheduleType: MedicationScheduleType.fixed,
      accentIndex: 0,
      phases: [
        for (final phase in taper.phases)
          MedicationPhase(
            dose: phase.dose,
            unit: phase.unit,
            durationDays: phase.days,
          ),
      ],
      createdAt: now,
      updatedAt: now,
    );
    final l10n = AppLocalizations.of(context)!;
    final typography = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recordTaperTimelineFor(name),
            style: typography.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: Spacing.sm),
          TaperTimeline(
            key: const Key('medicine-taper-timeline'),
            medication: medication,
            now: now,
            currentLabel: l10n.recordTaperCurrent,
            pastLabel: l10n.recordTaperPast,
            upcomingLabel: l10n.recordTaperUpcoming,
            ongoingDescription: l10n.recordTaperOngoing,
          ),
        ],
      ),
    );
  }
}
