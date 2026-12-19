import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/utils/record_time_format.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_hydration_tile.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `water.hydration_tile` component.
///
/// Reads today's water summary and the user's target (glasses × 250 ml), and
/// writes quick-add records through the existing DailyRecord repository.
class HydrationSection extends ConsumerWidget {
  const HydrationSection({super.key});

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

    return MealHydrationTile(
      key: const Key('hydration-card'),
      amountMl: amountMl,
      goalMl: targetMl,
      title: l10n.recordHydrationTitle,
      goalLabel: l10n.recordHydrationGoal,
      add250Label: l10n.recordHydrationAdd250,
      add500Label: l10n.recordHydrationAdd500,
      onAdd250: () => _addWater(ref, dashboard, 250),
      onAdd500: () => _addWater(ref, dashboard, 500),
    );
  }

  Future<void> _addWater(
    WidgetRef ref,
    RecordDashboard dashboard,
    int ml,
  ) async {
    final now = clock.now();
    final repo = ref.read(dailyRecordRepositoryProvider);
    final result = await repo
        .create(
          DailyRecordCreateInput(
            kind: DailyRecordKind.water,
            occurredAt: formatRecordDate(dashboard.selectedDate),
            occurredTime: formatHourMinute(now.hour, now.minute),
            value: '$ml',
            unit: 'ml',
          ),
        )
        .run();
    result.fold(
      (failure) => ref
          .read(talkerProvider)
          .error('HydrationSection.addWater: failed: $failure'),
      (_) => ref
          .read(dataChangeBusProvider.notifier)
          .emit(DataChangeTopic.dailyRecords),
    );
  }
}
