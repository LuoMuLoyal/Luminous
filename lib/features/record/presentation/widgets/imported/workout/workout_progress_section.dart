import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/workout_progress_chart.dart';
import 'package:luminous/features/record/presentation/widgets/shared/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `trend.measurement_progress` component.
///
/// Maps the selected dashboard trend's points to the vendored My-Workouts
/// progress chart (MIT). Dates are anchored to the dashboard's selected date.
class WorkoutProgressSection extends ConsumerWidget {
  const WorkoutProgressSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null || dashboard.trends.isEmpty) {
      return const SizedBox.shrink();
    }
    final trend = dashboard.trends.first;
    if (trend.points.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final selected = dashboard.selectedDate;
    final records = <MeasurementRecord>[
      for (var i = 0; i < trend.points.length; i++)
        MeasurementRecord(
          date: DateTime(
            selected.year,
            selected.month,
            selected.day - (trend.points.length - 1 - i),
          ),
          value: trend.points[i],
        ),
    ];
    final accent = trend.color.solid(context);
    final muted = SemanticColor.neutral.solid(context);
    final surface = theme.colors.background;

    return FCard(
      key: const Key('workout-progress-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recordCopy(l10n, trend.titleKey),
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
            MeasurementProgressChart(
              records: records,
              unit: '',
              accentColor: accent,
              textColor: theme.colors.foreground,
              subTextColor: muted,
              surfaceColor: surface,
              height: 140,
            ),
          ],
        ),
      ),
    );
  }
}
