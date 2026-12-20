// Ported from chathushkaimasara/My-Workouts (MIT License).
// Source: lib/models/workout_models.dart
// Commit: 32ea39b (https://github.com/chathushkaimasara/My-Workouts/commit/32ea39b)
// Copyright (c) 2026 Chathushka Imasara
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
// Adapted for Luminous: mutable ChangeNotifier/SharedPreferences state removed;
// models are immutable pure-Dart entities without toJson/fromJson persistence.

/// One exercise row inside a workout day.
class WorkoutExercise {
  const WorkoutExercise({
    required this.id,
    required this.name,
    this.sets = 3,
    this.reps = 10,
    this.rpe,
    this.isCompleted = false,
    this.isDivider = false,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final String? rpe;
  final bool isCompleted;
  final bool isDivider;
}

/// A named workout day with its ordered exercises and scheduled weekdays
/// (`1=Mon .. 7=Sun`, matching `DateTime.weekday`).
class WorkoutDay {
  const WorkoutDay({
    required this.id,
    required this.name,
    required this.exercises,
    this.scheduledDays = const <int>[],
  });

  final String id;
  final String name;
  final List<WorkoutExercise> exercises;
  final List<int> scheduledDays;

  bool isScheduledOn(int weekday) => scheduledDays.contains(weekday);
}

/// A strength-workout time range.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.dayId,
    required this.dayName,
    required this.startTime,
    this.endTime,
  });

  final String id;
  final String dayId;
  final String dayName;
  final DateTime startTime;
  final DateTime? endTime;

  Duration? get duration => endTime?.difference(startTime);
}

/// A logged weight attempt for one exercise.
class WeightRecord {
  const WeightRecord({
    required this.date,
    required this.weight,
    this.unit = 'lbs',
    this.reps = 1,
  });

  final DateTime date;
  final double weight;
  final String unit;
  final int reps;
}
