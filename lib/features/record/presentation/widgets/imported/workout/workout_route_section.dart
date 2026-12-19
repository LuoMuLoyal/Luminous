import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/imported_data.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/workout_route_preview.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `workout.route_preview` component.
///
/// Finds the first activity record of the selected day and loads its trail
/// from Lucent (`/api/v1/trails/{recordId}`, issue #92). Hidden when the day
/// has no activity record or no saved trail.
class WorkoutRouteSection extends ConsumerWidget {
  const WorkoutRouteSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(importedDayRecordsProvider).asData?.value ??
        const <DailyRecordItem>[];
    DailyRecordItem? activity;
    for (final record in records) {
      if (record.kind == DailyRecordKind.activity) {
        activity = record;
        break;
      }
    }
    if (activity == null) return const SizedBox.shrink();
    final trail = ref.watch(importedTrailProvider(activity.id)).asData?.value;
    if (trail == null || trail.points.isEmpty) return const SizedBox.shrink();
    final points = <RunPoint>[
      for (final point in trail.points)
        if (DateTime.tryParse(point.timestamp) case final timestamp?)
          RunPoint(
            lat: point.lat.toDouble(),
            lng: point.lng.toDouble(),
            timestamp: timestamp,
            altitude: point.altitudeM?.toDouble(),
            speedMps: point.speedMps?.toDouble(),
          ),
    ];
    if (points.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: FCard(
        key: const Key('workout-route-card'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recordTrailPreviewTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.md),
              SizedBox(
                height: 180,
                width: double.infinity,
                child: RoutePreviewCanvas(
                  points: points,
                  routeColor: SemanticColor.primary.solid(context),
                  gridColor: SemanticColor.neutral.border(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
