import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/activity/week_bars.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `water.week_bars` component.
///
/// Plots the hydration trend points as seven daily bars against the user's
/// daily water target using the vendored FITNS [WeekBars] (MIT).
class WeekBarsSection extends ConsumerWidget {
  const WeekBarsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null || dashboard.trends.isEmpty) {
      return const SizedBox.shrink();
    }
    final trend = dashboard.trends.firstWhere(
      (item) => item.kind == RecordTrendKind.hydration,
      orElse: () => dashboard.trends.first,
    );
    if (trend.points.isEmpty) return const SizedBox.shrink();
    final targetCount =
        ref.watch(recordWaterTargetCountProvider).asData?.value ??
        recordWaterDefaultTargetCount;
    final goal = targetCount * recordWaterMlPerCount;
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final selected = dashboard.selectedDate;
    final days = <({DateTime day, int value})>[
      for (var i = 0; i < trend.points.length; i++)
        (
          day: DateTime(
            selected.year,
            selected.month,
            selected.day - (trend.points.length - 1 - i),
          ),
          value: trend.points[i].round(),
        ),
    ];

    return FCard(
      key: const Key('week-bars-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.recordHydrationTitle,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
            WeekBars(
              days: days,
              goal: goal,
              highlight: selected,
              describe: (value) => '$value ml',
            ),
          ],
        ),
      ),
    );
  }
}
