import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/editors/taper_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/taper_timeline.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `dose.taper_timeline`.
///
/// Finds the first medicine with a configured taper plan in `/api/v1/meds`
/// and renders its dated phases. Without a taper (but with stock medicines)
/// it offers the create entry point; tapping Edit opens the full editor.
class TaperTimelineSection extends ConsumerWidget {
  const TaperTimelineSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(importedMedStockProvider).asData?.value;
    if (stock == null || stock.items.isEmpty) {
      return const SizedBox.shrink();
    }
    final taper = ref.watch(importedFirstTaperProvider).asData?.value;
    final l10n = AppLocalizations.of(context)!;
    if (taper == null || taper.phases.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: FCard(
          key: const Key('medicine-taper-empty-card'),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recordTaperEmptyTitle,
                  style: context.theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  l10n.recordTaperEmptyBody,
                  style: context.theme.typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
                const SizedBox(height: Spacing.md),
                ImportedTouchTarget(
                  child: FButton(
                    key: const Key('medicine-taper-add-button'),
                    variant: FButtonVariant.outline,
                    onPress: () => showTaperEditorSheet(
                      context,
                      stock: stock.items,
                      initialMedId: stock.items.first.medId,
                    ),
                    child: Text(
                      l10n.recordTaperAddAction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    String name = taper.medId;
    for (final item in stock.items) {
      if (item.medId == taper.medId) {
        name = item.name;
        break;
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
    final typography = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.recordTaperTimelineFor(name),
                style: typography.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              ImportedTouchTarget(
                child: FButton(
                  key: const Key('medicine-taper-edit-button'),
                  variant: FButtonVariant.ghost,
                  onPress: () => showTaperEditorSheet(
                    context,
                    stock: stock.items,
                    initialMedId: taper.medId,
                    initialTaper: taper,
                  ),
                  child: Text(
                    l10n.recordTaperEditAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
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
