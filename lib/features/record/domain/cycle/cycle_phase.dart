// Adapted from photosunthesis/awesome-period-tracker (BSD 3-Clause License).
// Sources: lib/data/services/forecast_service.dart,
//          lib/domain/models/forecast.dart,
//          lib/domain/models/menstruation_phase.dart
// Commit: 25a8692
// (https://github.com/photosunthesis/awesome-period-tracker/commit/25a8692)
// Copyright (c) 2025 Sun Adriann Envidiado
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice, this
//    list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
// SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
// OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Adapted for Luminous: the upstream RapidAPI/Gemini forecast service is NOT
// used; cycle length, period length, period starts and fertile windows are
// derived locally from `CycleEntry` period events with the same defaults and
// phase rules. Prediction-only or uncertain entries never drive the forecast.
// Wellness estimate only; not medical advice.

import '../entities/extensions/cycle_entry.dart';

/// One of the four cycle phases shown by the phase cards.
enum CyclePhase { menstruation, follicular, ovulation, luteal }

const int defaultCycleLengthDays = 28;
const int defaultPeriodLengthDays = 5;
const int _periodClusterGapDays = 5;
const int _lutealOffsetDays = 14;
const int _fertileWindowPreOvulationDays = 5;
const int _maxMeasuredPeriodDays = 14;

/// Local cycle forecast for one date.
class CycleForecast {
  const CycleForecast({
    required this.date,
    required this.dayOfCycle,
    required this.daysUntilNextPeriod,
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.phase,
    required this.nextPeriodStart,
    required this.fertileWindowStart,
    required this.fertileWindowEnd,
    required this.isFertile,
    required this.daysUntilNextFertileWindow,
  });

  final DateTime date;
  final int dayOfCycle;
  final int daysUntilNextPeriod;
  final int averageCycleLength;
  final int averagePeriodLength;
  final CyclePhase phase;
  final DateTime nextPeriodStart;
  final DateTime fertileWindowStart;
  final DateTime fertileWindowEnd;
  final bool isFertile;
  final int daysUntilNextFertileWindow;
}

/// Computes the local cycle forecast for [date] from the user's [entries].
///
/// Returns `null` when there is no actual (non-predicted, non-uncertain)
/// period event on or before [date]; the phase card hides instead of inventing
/// a cycle.
CycleForecast? cycleForecastForDate({
  required DateTime date,
  required List<CycleEntry> entries,
}) {
  final target = _dayOnly(date);
  final actualPeriodDates = <DateTime>{};
  final actualFertileDates = <DateTime>{};
  for (final entry in entries) {
    if (entry.predicted || entry.uncertain) continue;
    final day = _dayOnly(entry.date);
    if (entry.type == CycleEntryType.period) {
      actualPeriodDates.add(day);
    } else if (entry.type == CycleEntryType.fertile) {
      actualFertileDates.add(day);
    }
  }
  if (actualPeriodDates.isEmpty) return null;

  final periodDates = actualPeriodDates.toList()..sort();
  final periodStarts = _findPeriodStartDates(periodDates);
  if (periodStarts.isEmpty) return null;

  final averagePeriodLength = _averagePeriodLength(periodDates, periodStarts);
  final averageCycleLength = _averageCycleLength(periodStarts);

  DateTime? currentStart;
  for (final start in periodStarts) {
    if (!start.isAfter(target)) {
      currentStart = start;
    } else {
      break;
    }
  }
  if (currentStart == null) return null;

  final isCurrentlyInPeriod = actualPeriodDates.contains(target);
  final dayOfCycle = target.difference(currentStart).inDays + 1;

  var nextPeriodStart = currentStart.add(Duration(days: averageCycleLength));
  while (nextPeriodStart.isBefore(target)) {
    nextPeriodStart = nextPeriodStart.add(Duration(days: averageCycleLength));
  }
  final daysUntilNextPeriod = isCurrentlyInPeriod
      ? 0
      : nextPeriodStart.difference(target).inDays;

  final currentFertileStart = nextPeriodStart.subtract(
    const Duration(days: _lutealOffsetDays + _fertileWindowPreOvulationDays),
  );
  final currentFertileEnd = nextPeriodStart.subtract(
    const Duration(days: _lutealOffsetDays),
  );
  final predictedFertile =
      !target.isBefore(currentFertileStart) &&
      !target.isAfter(currentFertileEnd);
  final isFertile = actualFertileDates.contains(target) || predictedFertile;

  DateTime fertileWindowStart;
  DateTime fertileWindowEnd;
  if (target.isAfter(currentFertileEnd)) {
    final followingPeriod = nextPeriodStart.add(
      Duration(days: averageCycleLength),
    );
    final followingOvulation = followingPeriod.subtract(
      const Duration(days: _lutealOffsetDays),
    );
    fertileWindowStart = followingOvulation.subtract(
      const Duration(days: _fertileWindowPreOvulationDays),
    );
    fertileWindowEnd = followingOvulation;
  } else {
    fertileWindowStart = currentFertileStart;
    fertileWindowEnd = currentFertileEnd;
  }
  final int daysUntilNextFertileWindow;
  if (isFertile) {
    daysUntilNextFertileWindow = 0;
  } else {
    final difference = fertileWindowStart.difference(target).inDays;
    daysUntilNextFertileWindow = difference > 0 ? difference : 0;
  }

  final phase = _determinePhase(
    dayOfCycle: dayOfCycle,
    daysUntilNextPeriod: daysUntilNextPeriod,
    isCurrentlyInPeriod: isCurrentlyInPeriod,
    isFertile: isFertile,
  );

  return CycleForecast(
    date: target,
    dayOfCycle: dayOfCycle,
    daysUntilNextPeriod: daysUntilNextPeriod,
    averageCycleLength: averageCycleLength,
    averagePeriodLength: averagePeriodLength,
    phase: phase,
    nextPeriodStart: nextPeriodStart,
    fertileWindowStart: fertileWindowStart,
    fertileWindowEnd: fertileWindowEnd,
    isFertile: isFertile,
    daysUntilNextFertileWindow: daysUntilNextFertileWindow,
  );
}

List<DateTime> _findPeriodStartDates(List<DateTime> sortedPeriodDates) {
  final starts = <DateTime>[sortedPeriodDates.first];
  for (var index = 1; index < sortedPeriodDates.length; index++) {
    final current = sortedPeriodDates[index];
    final previousStart = starts.last;
    final daysSinceStart = current.difference(previousStart).inDays;
    if (daysSinceStart > defaultCycleLengthDays) {
      var isNewCycle = true;
      for (var prevIndex = index - 1; prevIndex >= 0; prevIndex--) {
        final previousDate = sortedPeriodDates[prevIndex];
        final daysFromPrevious = current.difference(previousDate).inDays;
        if (daysFromPrevious <= _periodClusterGapDays) {
          isNewCycle = false;
          break;
        }
        if (daysFromPrevious > defaultCycleLengthDays) break;
      }
      if (isNewCycle) starts.add(current);
    }
  }
  return starts;
}

int _averagePeriodLength(
  List<DateTime> periodDates,
  List<DateTime> periodStarts,
) {
  final lengths = <int>[];
  for (final start in periodStarts) {
    var run = 0;
    for (var offset = 0; offset < _maxMeasuredPeriodDays; offset++) {
      if (periodDates.contains(start.add(Duration(days: offset)))) {
        run += 1;
      } else {
        break;
      }
    }
    if (run > 0) lengths.add(run);
  }
  if (lengths.isEmpty) return defaultPeriodLengthDays;
  final total = lengths.fold<int>(0, (sum, length) => sum + length);
  return (total / lengths.length).round();
}

int _averageCycleLength(List<DateTime> periodStarts) {
  if (periodStarts.length < 2) return defaultCycleLengthDays;
  final lengths = <int>[];
  for (var index = 1; index < periodStarts.length; index++) {
    final days = periodStarts[index].difference(periodStarts[index - 1]).inDays;
    if (days > 0) lengths.add(days);
  }
  if (lengths.isEmpty) return defaultCycleLengthDays;
  final total = lengths.fold<int>(0, (sum, length) => sum + length);
  return (total / lengths.length).round();
}

CyclePhase _determinePhase({
  required int dayOfCycle,
  required int daysUntilNextPeriod,
  required bool isCurrentlyInPeriod,
  required bool isFertile,
}) {
  if (isCurrentlyInPeriod) return CyclePhase.menstruation;
  if (isFertile) return CyclePhase.ovulation;
  if (daysUntilNextPeriod >= 0 && daysUntilNextPeriod <= 2) {
    return CyclePhase.luteal;
  }
  final percentage = (daysUntilNextPeriod / dayOfCycle) * 100;
  if (percentage >= 75) return CyclePhase.follicular;
  if (percentage >= 50) return CyclePhase.ovulation;
  return CyclePhase.luteal;
}

DateTime _dayOnly(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
