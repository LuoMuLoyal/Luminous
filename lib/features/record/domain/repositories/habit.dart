import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/habit.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain boundary for Lucent habits and check-ins (`/api/v1/habits`).
abstract interface class HabitRepository {
  TaskEither<LucentFailure, HabitListData> listHabits({
    bool? active,
    int? limit,
  });

  TaskEither<LucentFailure, HabitEntry> createHabit(CreateHabitInput input);

  TaskEither<LucentFailure, HabitEntry> updateHabit(
    String id,
    UpdateHabitInput input,
  );

  TaskEither<LucentFailure, void> deleteHabit(String id);

  TaskEither<LucentFailure, HabitCheckinListData> listHabitCheckins({
    required DateTime from,
    required DateTime to,
    int? limit,
  });

  TaskEither<LucentFailure, HabitCheckinEntry> saveHabitCheckin({
    required String habitId,
    required DateTime date,
    required int count,
  });

  TaskEither<LucentFailure, void> deleteHabitCheckin({
    required String habitId,
    required DateTime date,
  });
}
