import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/features/record/domain/entities/extensions/habit.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/providers/imported/habits.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/habit/progress_ring.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `habit.progress_ring` component.
///
/// Shows active habits with today's count/progress; tapping adds one check-in
/// (capped at the daily target). Hidden when no active habits exist.
class HabitProgressRingSection extends ConsumerWidget {
  const HabitProgressRingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = habitToday();
    final habits = ref.watch(importedHabitsProvider).asData?.value;
    final checkins = ref
        .watch(importedHabitCheckinsProvider(today))
        .asData
        ?.value;
    if (habits == null || habits.isEmpty) return const SizedBox.shrink();
    final counts = <String, int>{
      for (final checkin in checkins ?? const <HabitCheckinEntry>[])
        checkin.habitId: checkin.count,
    };
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: FCard(
        key: const Key('habit-progress-ring-card'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.recordHabitTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.md),
              for (final habit in habits) ...[
                _HabitRow(
                  habit: habit,
                  count: counts[habit.id] ?? 0,
                  onCheckIn: () =>
                      _checkIn(ref, habit.id, counts[habit.id] ?? 0),
                ),
                if (habit != habits.last) const SizedBox(height: Spacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkIn(WidgetRef ref, String habitId, int count) async {
    final result = await ref
        .read(habitRepositoryProvider)
        .saveHabitCheckin(
          habitId: habitId,
          date: habitToday(),
          count: count + 1,
        )
        .run();
    result.fold(
      (failure) =>
          ref.read(talkerProvider).warning('Habit check-in failed: $failure'),
      (_) => ref
          .read(dataChangeBusProvider.notifier)
          .emit(DataChangeTopic.dailyRecords),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.count,
    required this.onCheckIn,
  });

  final HabitEntry habit;
  final int count;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final target = habit.targetPerDay;
    final completed = count >= target;
    final value = target <= 0 ? 0.0 : (count / target).clamp(0.0, 1.0);
    return Row(
      children: [
        HitTarget(
          child: Semantics(
            button: !completed,
            label: l10n.recordHabitCheckInAction,
            child: GestureDetector(
              key: Key('habit-check-in-${habit.id}'),
              onTap: completed ? null : onCheckIn,
              child: HabitProgressRing(
                value: value,
                completed: completed,
                color: SemanticColor.primary.solid(context),
                trackColor: SemanticColor.primary.muted(context),
                semanticsLabel: habit.name,
              ),
            ),
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                habit.name,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.recordHabitProgress(count, target),
                style: theme.typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
