import 'package:clock/clock.dart';
import 'package:luminous/features/record/domain/entities/extensions/habit.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habits.g.dart';

/// Active habits for the record surface.
@riverpod
Future<List<HabitEntry>> importedHabits(Ref ref) async {
  final result = await ref
      .watch(habitRepositoryProvider)
      .listHabits(active: true, limit: 100)
      .run();
  return result.fold((failure) => throw failure, (data) => data.items);
}

/// Check-ins covering [day] (local calendar date).
@riverpod
Future<List<HabitCheckinEntry>> importedHabitCheckins(
  Ref ref,
  DateTime day,
) async {
  final date = DateTime(day.year, day.month, day.day);
  final result = await ref
      .watch(habitRepositoryProvider)
      .listHabitCheckins(from: date, to: date, limit: 500)
      .run();
  return result.fold((failure) => throw failure, (data) => data.items);
}

/// Local calendar date used by the habit ring card.
DateTime habitToday() {
  final now = clock.now();
  return DateTime(now.year, now.month, now.day);
}
