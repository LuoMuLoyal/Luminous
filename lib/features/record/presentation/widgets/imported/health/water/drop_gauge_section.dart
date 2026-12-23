import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/water/drop_gauge.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `water.drop_gauge` component.
///
/// Reuses today's water summary and the user's target; the card stays hidden
/// until the dashboard state is ready rather than showing a fabricated zero.
class WaterDropGaugeSection extends ConsumerWidget {
  const WaterDropGaugeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null) return const SizedBox.shrink();

    RecordSummaryItem? water;
    for (final item in dashboard.summary.items) {
      if (item.type == RecordEntryType.water) {
        water = item;
        break;
      }
    }
    final amountMl = double.tryParse(water?.value ?? '') ?? 0;
    final targetCount =
        ref.watch(recordWaterTargetCountProvider).asData?.value ??
        recordWaterDefaultTargetCount;
    final targetMl = (targetCount * recordWaterMlPerCount).toDouble();
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final amount =
        '${amountMl.round()} / ${targetMl.round()} ${l10n.recordWaterUnitMl}';

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: FCard(
        key: const Key('water-drop-gauge-card'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.recordHydrationTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              Center(
                child: WaterDropGauge(
                  key: const Key('water-drop-gauge'),
                  currentMl: amountMl,
                  goalMl: targetMl,
                  color: SemanticColor.primary.solid(context),
                  trackColor: SemanticColor.primary.muted(context),
                  amountLabel: amount,
                  semanticsLabel: '${l10n.recordHydrationTitle}, $amount',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
