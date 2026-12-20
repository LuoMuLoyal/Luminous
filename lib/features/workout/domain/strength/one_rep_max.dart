// Ported from chathushkaimasara/My-Workouts (MIT License).
// Source: lib/state/workout_state.dart (`_calculateUniversal1RM`, `addWeightRecord`)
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

const double _lbsPerKg = 2.20462;

/// Epley one-rep max normalized to kilograms; `lbs` is converted first and
/// `reps <= 1` returns the lifted weight unchanged (in kg).
double epleyOneRepMax({
  required double weight,
  required String unit,
  required int reps,
}) {
  final normalizedKg = unit == 'lbs' ? weight / _lbsPerKg : weight;
  if (reps <= 1) return normalizedKg;
  return normalizedKg * (1 + reps / 30.0);
}

/// Highest 1RM among [records], or `null` when empty.
double? bestOneRepMax(Iterable<WeightRecord> records) {
  double? best;
  for (final record in records) {
    final value = epleyOneRepMax(
      weight: record.weight,
      unit: record.unit,
      reps: record.reps,
    );
    if (best == null || value > best) {
      best = value;
    }
  }
  return best;
}

/// Whether a new attempt beats every prior record (first record is always a PR).
bool isNewPersonalRecord({
  required Iterable<WeightRecord> existing,
  required double weight,
  required String unit,
  required int reps,
}) {
  final best = bestOneRepMax(existing);
  if (best == null) return true;
  final candidate = epleyOneRepMax(weight: weight, unit: unit, reps: reps);
  return candidate > best;
}
