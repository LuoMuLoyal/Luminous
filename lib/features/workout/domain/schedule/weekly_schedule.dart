// Ported from chathushkaimasara/My-Workouts (MIT License).
// Source: lib/state/workout_state.dart (weekly schedule section)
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

import '../entities/workout.dart';

const List<String> _weekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

bool isValidWeekday(int weekday) => weekday >= 1 && weekday <= 7;

/// Workout days scheduled for [weekday] (`1=Mon .. 7=Sun`).
List<WorkoutDay> workoutsScheduledOn(Iterable<WorkoutDay> days, int weekday) {
  if (!isValidWeekday(weekday)) {
    throw ArgumentError.value(weekday, 'weekday', 'must be in 1..7');
  }
  return days
      .where((day) => day.isScheduledOn(weekday))
      .toList(growable: false);
}

String weekdayShortName(int weekday) {
  if (!isValidWeekday(weekday)) {
    throw ArgumentError.value(weekday, 'weekday', 'must be in 1..7');
  }
  return _weekdayNames[weekday - 1];
}

/// Comma-separated short weekday label such as `Mon, Thu`; empty when the
/// day has no schedule.
String scheduleLabel(WorkoutDay day) {
  return day.scheduledDays.map(weekdayShortName).join(', ');
}
