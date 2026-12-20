import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/workout/domain/attendance/gym_attendance.dart';
import 'package:luminous/features/workout/domain/entities/workout.dart';
import 'package:luminous/features/workout/domain/schedule/weekly_schedule.dart';
import 'package:luminous/features/workout/domain/sessions/workout_analytics.dart';
import 'package:luminous/features/workout/domain/strength/one_rep_max.dart';

void main() {
  group('one-rep max', () {
    test('uses Epley with pounds normalized to kilograms', () {
      expect(epleyOneRepMax(weight: 100, unit: 'kg', reps: 1), 100);
      expect(epleyOneRepMax(weight: 80, unit: 'kg', reps: 0), 80);
      expect(
        epleyOneRepMax(weight: 100, unit: 'kg', reps: 10),
        closeTo(133.3333, 0.001),
      );
      expect(
        epleyOneRepMax(weight: 220, unit: 'lbs', reps: 1),
        closeTo(220 / 2.20462, 0.0001),
      );
    });

    test(
      'marks the first and strictly higher attempts as personal records',
      () {
        final existing = <WeightRecord>[
          WeightRecord(
            date: DateTime(2026, 1, 1),
            weight: 100,
            unit: 'kg',
            reps: 5,
          ),
        ];
        expect(
          isNewPersonalRecord(
            existing: existing,
            weight: 100,
            unit: 'kg',
            reps: 5,
          ),
          isFalse,
        );
        expect(
          isNewPersonalRecord(
            existing: existing,
            weight: 105,
            unit: 'kg',
            reps: 5,
          ),
          isTrue,
        );
        expect(
          isNewPersonalRecord(
            existing: const [],
            weight: 60,
            unit: 'lbs',
            reps: 8,
          ),
          isTrue,
        );
        expect(bestOneRepMax(const []), isNull);
      },
    );
  });

  group('weekly schedule', () {
    const pushDay = WorkoutDay(
      id: 'push',
      name: 'Push',
      scheduledDays: [1, 4],
      exercises: [
        WorkoutExercise(id: 'bench', name: 'Bench Press', sets: 4, reps: 8),
      ],
    );
    const pullDay = WorkoutDay(
      id: 'pull',
      name: 'Pull',
      scheduledDays: [2],
      exercises: [],
    );

    test('filters days by weekday and formats labels', () {
      expect(workoutsScheduledOn([pushDay, pullDay], 1), [pushDay]);
      expect(workoutsScheduledOn([pushDay, pullDay], 3), isEmpty);
      expect(scheduleLabel(pushDay), 'Mon, Thu');
      expect(scheduleLabel(pullDay), 'Tue');
      expect(workoutDayWithNoSchedule().isScheduledOn(1), isFalse);
    });

    test('rejects weekdays outside 1..7', () {
      expect(isValidWeekday(1), isTrue);
      expect(isValidWeekday(7), isTrue);
      expect(isValidWeekday(0), isFalse);
      expect(() => weekdayShortName(8), throwsArgumentError);
      expect(() => workoutsScheduledOn([pushDay], 0), throwsArgumentError);
    });
  });

  group('gym attendance', () {
    test('formats and parses valid date keys only', () {
      expect(formatGymDateKey(DateTime(2026, 3, 5)), '2026-03-05');
      expect(parseGymDateKey(' 2026-03-05 '), DateTime(2026, 3, 5));
      expect(parseGymDateKey('2024-02-29'), DateTime(2024, 2, 29));
      expect(parseGymDateKey('2026-02-29'), isNull);
      expect(parseGymDateKey('2026-02-30'), isNull);
      expect(parseGymDateKey('1999-12-31'), isNull);
      expect(parseGymDateKey('2101-01-01'), isNull);
      expect(parseGymDateKey('not-a-date'), isNull);
      expect(parseGymDateKey('2026-13-01'), isNull);
    });

    test('toggles, sets and counts check-ins by year and month', () {
      final days = <String>{};
      final date = DateTime(2026, 3, 5);
      expect(toggleGymDay(days, date), isTrue);
      expect(isGymDay(days, date), isTrue);
      expect(toggleGymDay(days, date), isFalse);
      expect(days, isEmpty);

      setGymDay(days, DateTime(2026, 3, 5), true);
      setGymDay(days, DateTime(2026, 3, 9), true);
      setGymDay(days, DateTime(2025, 12, 31), true);
      expect(gymDayCountForYear(days, 2026), 2);
      expect(gymDayCountForMonth(days, 2026, 3), 2);
      expect(gymDayCountForMonth(days, 2026, 4), 0);
      expect(availableGymYears(days, now: DateTime(2027, 1, 1)), [
        2025,
        2026,
        2027,
      ]);
      setGymDay(days, DateTime(2025, 12, 31), false);
      expect(isGymDay(days, DateTime(2025, 12, 31)), isFalse);
    });
  });

  group('workout analytics', () {
    final sessions = <WorkoutSessionLog>[
      WorkoutSessionLog(
        workoutName: 'Upper Body',
        date: DateTime(2026, 6, 10, 9),
        durationSeconds: 3600,
        exercises: const [
          LoggedExercise(name: 'Bench', weight: 100, reps: 5, sets: 3),
          LoggedExercise(name: 'Row', weight: 80, reps: 10, sets: 3),
          LoggedExercise(name: 'Plank', isCompleted: true),
        ],
      ),
      WorkoutSessionLog(
        workoutName: 'Lower Body',
        date: DateTime(2026, 6, 12, 18),
        durationSeconds: 1800,
        exercises: const [
          LoggedExercise(name: 'Squat', weight: 120, reps: 5, sets: 3),
          LoggedExercise(name: 'Bench', weight: 100, reps: 10, sets: 3),
        ],
      ),
      WorkoutSessionLog(
        workoutName: 'Upper Body',
        date: DateTime(2026, 6, 1, 9),
        durationSeconds: 1200,
        exercises: const [
          LoggedExercise(name: 'Bench', weight: 100, reps: 5, sets: 3),
        ],
      ),
    ];

    test('computes session volume and completed exercise counts', () {
      expect(sessions.first.totalVolume, 100 * 5 * 3 + 80 * 10 * 3);
      expect(sessions.first.totalExercises, 3);
      expect(sessions.first.completedExercises, 1);
      expect(
        totalSessionVolume([
          const LoggedExercise(name: 'A', weight: 10, reps: 3, sets: 2),
          const LoggedExercise(name: 'B'),
        ]),
        60,
      );
    });

    test('daily volume covers exactly the 7 days ending at reference day', () {
      final now = DateTime(2026, 6, 12, 20);
      final volume = dailyVolumeLast7Days(sessions, now);
      expect(volume.length, 7);
      expect(volume[DateTime(2026, 6, 6)], 0);
      expect(volume[DateTime(2026, 6, 10)], 100 * 5 * 3 + 80 * 10 * 3);
      expect(volume[DateTime(2026, 6, 12)], 120 * 5 * 3 + 100 * 10 * 3);
      expect(volume[DateTime(2026, 6, 1)], isNull);
    });

    test('analytics summary totals, average duration and top workout', () {
      final summary = analyzeWorkoutSessions(sessions);
      expect(summary.totalSessions, 3);
      expect(
        summary.totalVolume,
        100 * 5 * 3 + 80 * 10 * 3 + 120 * 5 * 3 + 100 * 10 * 3 + 100 * 5 * 3,
      );
      expect(summary.avgDurationMinutes, closeTo(36.6667, 0.001));
      final empty = analyzeWorkoutSessions(const []);
      expect(empty.totalSessions, 0);
      expect(empty.avgDurationMinutes, 0);
      expect(empty.topWorkoutName, isNull);
    });

    test('exercise history keeps positive volume points sorted by date', () {
      final history = exerciseVolumeHistory(sessions, 'Bench');
      expect(history, hasLength(3));
      expect(history.first.date, DateTime(2026, 6, 1, 9));
      expect(history.last.date, DateTime(2026, 6, 12, 18));
      expect(history.last.sessionVolume, 3000);
      expect(exerciseVolumeHistory(sessions, 'Plank'), isEmpty);
    });

    test('session duration and weekly/monthly counts match upstream rules', () {
      final now = DateTime(2026, 6, 12, 12);
      final history = <WorkoutSession>[
        WorkoutSession(
          id: '1',
          dayId: 'd1',
          dayName: 'Push',
          startTime: DateTime(2026, 6, 10, 9),
          endTime: DateTime(2026, 6, 10, 10, 30),
        ),
        WorkoutSession(
          id: '2',
          dayId: 'd2',
          dayName: 'Pull',
          startTime: DateTime(2026, 6, 1, 9),
          endTime: DateTime(2026, 6, 1, 9, 45),
        ),
        WorkoutSession(
          id: '3',
          dayId: 'd3',
          dayName: 'Legs',
          startTime: DateTime(2026, 6, 12, 11),
        ),
      ];
      expect(averageSessionDurationMinutes(history), 67.5);
      expect(averageSessionDurationMinutes(const []), 0);
      expect(weeklySessionCount(history, now), 2);
      expect(monthlySessionCount(history, now), 3);
      expect(monthlySessionCount(history, DateTime(2026, 7, 1)), 0);
    });
  });
}

WorkoutDay workoutDayWithNoSchedule() {
  return const WorkoutDay(id: 'rest', name: 'Rest', exercises: []);
}
