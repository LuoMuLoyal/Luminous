import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/cycle/cycle_phase.dart';
import 'package:luminous/features/record/presentation/providers/imported/cycle.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/cycle_phase_cards.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for `cycle.phase_cards`.
///
/// Derives today's cycle day, phase, next-period countdown and fertile window
/// locally from `/api/v1/cycle` period events (no remote prediction service)
/// and hides when there is no actual period data on or before today.
class CyclePhaseCardsSection extends ConsumerWidget {
  const CyclePhaseCardsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = clock.now();
    final day = DateTime(today.year, today.month, today.day);
    final forecast = ref
        .watch(importedCyclePhaseForecastProvider(day))
        .asData
        ?.value;
    if (forecast == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateFormat = DateFormat.MMMd(locale);
    final phaseLabel = switch (forecast.phase) {
      CyclePhase.menstruation => l10n.recordCyclePhaseMenstruation,
      CyclePhase.follicular => l10n.recordCyclePhaseFollicular,
      CyclePhase.ovulation => l10n.recordCyclePhaseOvulation,
      CyclePhase.luteal => l10n.recordCyclePhaseLuteal,
    };
    final nextPeriodTitle = forecast.daysUntilNextPeriod == 0
        ? l10n.recordCyclePhaseToday
        : l10n.recordCyclePhaseInDays(forecast.daysUntilNextPeriod);
    final fertileTitle = forecast.isFertile
        ? l10n.recordCyclePhaseToday
        : forecast.daysUntilNextFertileWindow == 0
        ? l10n.recordCyclePhaseToday
        : l10n.recordCyclePhaseInDays(forecast.daysUntilNextFertileWindow);
    final fertileRange =
        '${dateFormat.format(forecast.fertileWindowStart)} – '
        '${dateFormat.format(forecast.fertileWindowEnd)}';

    final cards = <CyclePhaseCardData>[
      CyclePhaseCardData(
        icon: SemanticIcons.recordClipboard,
        label: l10n.recordCyclePhaseDayLabel,
        title: l10n.recordCyclePhaseDayValue(forecast.dayOfCycle),
        subtitle: l10n.recordCyclePhaseCycleLength(forecast.averageCycleLength),
        color: SemanticColor.primary,
      ),
      CyclePhaseCardData(
        icon: SemanticIcons.statusInfo,
        label: l10n.recordCyclePhasePhaseLabel,
        title: phaseLabel,
        subtitle: l10n.recordCyclePhasePeriodLength(
          forecast.averagePeriodLength,
        ),
        color: SemanticColor.info,
      ),
      CyclePhaseCardData(
        icon: SemanticIcons.doseStartDate,
        label: l10n.recordCyclePhaseNextPeriodLabel,
        title: nextPeriodTitle,
        subtitle: dateFormat.format(forecast.nextPeriodStart),
        color: SemanticColor.warning,
      ),
      CyclePhaseCardData(
        icon: SemanticIcons.statusSuccess,
        label: l10n.recordCyclePhaseFertileLabel,
        title: fertileTitle,
        subtitle: fertileRange,
        color: SemanticColor.success,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: CyclePhaseCards(key: const Key('cycle-phase-cards'), cards: cards),
    );
  }
}
