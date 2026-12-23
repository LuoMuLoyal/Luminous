// Ported from TheodorAbel/PulseFit-Fitness-App (MIT License) and
// chathushkaimasara/My-Workouts (MIT License).
// PulseFit source: lib/data/workout_data.dart
//   (`logSession`, `getDailyVolumeLast7Days`, `getAnalyticsSummary`,
//    `getExerciseVolumeHistory`)
//   Commit: 3b4282f (https://github.com/TheodorAbel/PulseFit-Fitness-App/commit/3b4282f)
//   Copyright (c) 2026 Abel Tewodros
// My-Workouts source: lib/state/workout_state.dart (session tracking counts)
//   Commit: 32ea39b (https://github.com/chathushkaimasara/My-Workouts/commit/32ea39b)
//   Copyright (c) 2026 Chathushka Imasara
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: ChangeNotifier/Hive/SyncService/Firestore glue and
// stringly-typed session maps removed; inputs are typed pure-Dart DTOs.

import '../entities/workout.dart';

/// One exercise entry captured in a logged session.
class LoggedExercise {
  const LoggedExercise({
    required this.name,
    this.weight,
    this.reps,
    this.sets,
    this.isCompleted = false,
  });

  final String name;
  final double? weight;
  final int? reps;
  final int? sets;
  final bool isCompleted;

  double? get volume {
    final w = weight;
    final r = reps;
    final s = sets;
    if (w == null || r == null || s == null) return null;
    return w * r * s;
  }
}

/// One finished workout session in the analytics log.
class WorkoutSessionLog {
  const WorkoutSessionLog({
    required this.workoutName,
    required this.date,
    required this.durationSeconds,
    this.exercises = const <LoggedExercise>[],
  });

  final String workoutName;
  final DateTime date;
  final int durationSeconds;
  final List<LoggedExercise> exercises;

  double get totalVolume => totalSessionVolume(exercises);

  int get totalExercises => exercises.length;

  int get completedExercises =>
      exercises.where((exercise) => exercise.isCompleted).length;
}

/// Sum of `weight * reps * sets` over entries where all three parse.
double totalSessionVolume(Iterable<LoggedExercise> exercises) {
  var total = 0.0;
  for (final exercise in exercises) {
    total += exercise.volume ?? 0;
  }
  return total;
}

class WorkoutAnalyticsSummary {
  const WorkoutAnalyticsSummary({
    required this.totalSessions,
    required this.totalVolume,
    required this.avgDurationMinutes,
    required this.topWorkoutName,
    required this.topWorkoutVolume,
    required this.volumePerWorkout,
  });

  final int totalSessions;
  final double totalVolume;
  final double avgDurationMinutes;
  final String? topWorkoutName;
  final double topWorkoutVolume;
  final Map<String, double> volumePerWorkout;
}

/// Daily training volume for the 7 local calendar days ending on [now]'s day,
/// with zero-filled missing days (matching PulseFit's 7-day capacity card).
Map<DateTime, double> dailyVolumeLast7Days(
  Iterable<WorkoutSessionLog> sessions,
  DateTime now,
) {
  final start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 6));
  final today = DateTime(now.year, now.month, now.day);
  final dailyVolume = <DateTime, double>{};
  for (final session in sessions) {
    final local = session.date.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (day.isBefore(start) || day.isAfter(today)) continue;
    dailyVolume.update(
      day,
      (value) => value + session.totalVolume,
      ifAbsent: () => session.totalVolume,
    );
  }
  for (var i = 0; i < 7; i++) {
    final day = DateTime(start.year, start.month, start.day + i);
    dailyVolume.putIfAbsent(day, () => 0);
  }
  return dailyVolume;
}

/// Overall session count, total volume, average duration, and per-workout
/// volume ranking (ties keep the first workout seen).
WorkoutAnalyticsSummary analyzeWorkoutSessions(
  Iterable<WorkoutSessionLog> sessions,
) {
  final list = sessions.toList(growable: false);
  var totalVolume = 0.0;
  var totalDurationSeconds = 0;
  final volumePerWorkout = <String, double>{};
  for (final session in list) {
    totalVolume += session.totalVolume;
    totalDurationSeconds += session.durationSeconds;
    volumePerWorkout.update(
      session.workoutName,
      (value) => value + session.totalVolume,
      ifAbsent: () => session.totalVolume,
    );
  }
  final avgDurationMinutes = list.isEmpty
      ? 0.0
      : (totalDurationSeconds / list.length) / 60.0;
  String? topWorkoutName;
  var topWorkoutVolume = 0.0;
  for (final entry in volumePerWorkout.entries) {
    if (entry.value > topWorkoutVolume) {
      topWorkoutVolume = entry.value;
      topWorkoutName = entry.key;
    }
  }
  return WorkoutAnalyticsSummary(
    totalSessions: list.length,
    totalVolume: totalVolume,
    avgDurationMinutes: avgDurationMinutes,
    topWorkoutName: topWorkoutName,
    topWorkoutVolume: topWorkoutVolume,
    volumePerWorkout: Map.unmodifiable(volumePerWorkout),
  );
}

class ExerciseVolumePoint {
  const ExerciseVolumePoint({required this.date, required this.sessionVolume});

  final DateTime date;
  final double sessionVolume;
}

/// Dated per-session volume for one exercise, sorted ascending and omitting
/// sessions with no positive volume for that exercise.
List<ExerciseVolumePoint> exerciseVolumeHistory(
  Iterable<WorkoutSessionLog> sessions,
  String exerciseName,
) {
  final points = <ExerciseVolumePoint>[];
  for (final session in sessions) {
    var sessionVolume = 0.0;
    for (final exercise in session.exercises) {
      if (exercise.name == exerciseName) {
        sessionVolume += exercise.volume ?? 0;
      }
    }
    if (sessionVolume > 0) {
      points.add(
        ExerciseVolumePoint(date: session.date, sessionVolume: sessionVolume),
      );
    }
  }
  points.sort((a, b) => a.date.compareTo(b.date));
  return points;
}

/// Average duration in whole minutes of completed sessions; empty -> 0.
double averageSessionDurationMinutes(Iterable<WorkoutSession> sessions) {
  final completed = sessions.where((s) => s.endTime != null).toList();
  if (completed.isEmpty) return 0;
  var totalMinutes = 0;
  for (final session in completed) {
    final duration = session.duration;
    if (duration != null) {
      totalMinutes += duration.inMinutes;
    }
  }
  return totalMinutes / completed.length;
}

/// Sessions starting strictly after `now - 7 days`.
int weeklySessionCount(Iterable<WorkoutSession> sessions, DateTime now) {
  final weekAgo = now.subtract(const Duration(days: 7));
  return sessions.where((s) => s.startTime.isAfter(weekAgo)).length;
}

/// Sessions in the same calendar year and month as [now].
int monthlySessionCount(Iterable<WorkoutSession> sessions, DateTime now) {
  return sessions
      .where(
        (s) => s.startTime.year == now.year && s.startTime.month == now.month,
      )
      .length;
}
