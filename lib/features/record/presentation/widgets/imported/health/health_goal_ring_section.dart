import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_ring_gauge.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `health.goal_ring` component.
///
/// Uses the vendored HealthPi ring gauge (MIT) to show the daily water goal
/// against the record dashboard summary and user settings target.
class HealthGoalRingSection extends ConsumerWidget {
  const HealthGoalRingSection({super.key});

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
    final progress = targetMl <= 0
        ? 0.0
        : (amountMl / targetMl).clamp(0.0, 1.0);
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final accent = SemanticColor.primary.solid(context);

    return FCard(
      key: const Key('health-goal-ring-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 88,
              child: HealthRingGauge(
                fraction: progress,
                color: accent,
                trackColor: SemanticColor.primary.muted(context),
                strokeWidth: 6,
                center: Text(
                  '${(progress * 100).round()}%',
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: Spacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.recordHydrationTitle,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${amountMl.round()} / ${targetMl.round()} ml',
                    style: theme.typography.body.sm.copyWith(
                      color: SemanticColor.neutral.solid(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
