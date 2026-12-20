// Ported from the-momentum/open-wearables (MIT License).
// Source: backend/app/services/summaries_service.py
// Commit: 8211379 (https://github.com/the-momentum/open-wearables/commit/8211379)
// Copyright (c) 2025 Momentum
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
// Adapted for Luminous: repository/DB pagination and source-priority queries
// omitted; the pure daily sleep / activity / heart-rate zone summary rules are
// kept as pure Dart functions over DTOs.

import 'dart:math' as math;

import '../sleep/sleep_stages_analysis.dart';

/// Assumes ~30 years old when birth date is unavailable.
const int defaultMaxHeartRate = 190;

/// Steps per minute to be considered "active" by the step heuristic.
const int activeStepsThreshold = 30;

/// Standard floor height for floors-climbed calculation.
const double metersPerFloor = 3.0;

const double _hrZoneLightStart = 0.50;
const double _hrZoneLightEnd = 0.63;
const double _hrZoneModerateEnd = 0.76;
const double _hrZoneVigorousEnd = 0.93;

/// Max valid timestamp difference for a systolic/diastolic pair.
const int bpTimestampToleranceSeconds = 5;

/// User's max heart rate based on age (`220 - age`), clamped to at least 100.
int calculateMaxHeartRate({DateTime? birthDate, DateTime? referenceDate}) {
  if (birthDate == null) return defaultMaxHeartRate;
  final reference = referenceDate ?? DateTime.now();
  var age = reference.year - birthDate.year;
  if (reference.month < birthDate.month ||
      (reference.month == birthDate.month && reference.day < birthDate.day)) {
    age -= 1;
  }
  return math.max(220 - age, 100);
}

class HeartRateZoneThresholds {
  const HeartRateZoneThresholds({
    required this.lightMin,
    required this.lightMax,
    required this.moderateMax,
    required this.vigorousMax,
  });

  final int lightMin;
  final int lightMax;
  final int moderateMax;
  final int vigorousMax;
}

/// Heart-rate zone thresholds as percentages of max HR.
HeartRateZoneThresholds heartRateZoneThresholds(int maxHr) {
  return HeartRateZoneThresholds(
    lightMin: (maxHr * _hrZoneLightStart).floor(),
    lightMax: (maxHr * _hrZoneLightEnd).floor(),
    moderateMax: (maxHr * _hrZoneModerateEnd).floor(),
    vigorousMax: (maxHr * _hrZoneVigorousEnd).floor(),
  );
}

enum HeartRateZone { light, moderate, vigorous }

/// Classifies one bpm reading into the light / moderate / vigorous bands;
/// readings outside all three bands return `null`.
HeartRateZone? heartRateZoneFor(num bpm, HeartRateZoneThresholds thresholds) {
  if (bpm < thresholds.lightMin || bpm > thresholds.vigorousMax) return null;
  if (bpm <= thresholds.lightMax) return HeartRateZone.light;
  if (bpm <= thresholds.moderateMax) return HeartRateZone.moderate;
  return HeartRateZone.vigorous;
}

class SleepStagesSummary {
  const SleepStagesSummary({
    this.deepMinutes,
    this.lightMinutes,
    this.remMinutes,
    this.awakeMinutes,
  });

  final double? deepMinutes;
  final double? lightMinutes;
  final double? remMinutes;
  final double? awakeMinutes;

  bool get hasStageData =>
      deepMinutes != null ||
      lightMinutes != null ||
      remMinutes != null ||
      awakeMinutes != null;
}

class SleepSessionInput {
  const SleepSessionInput({
    required this.startTime,
    required this.endTime,
    required this.isNap,
    this.durationMinutes,
    this.zoneOffset,
    this.stages,
  });

  final DateTime startTime;
  final DateTime endTime;
  final bool isNap;
  final double? durationMinutes;
  final Duration? zoneOffset;
  final List<SleepStageInterval>? stages;
}

class SleepSummaryInput {
  const SleepSummaryInput({
    required this.sessions,
    this.minStartTime,
    this.maxEndTime,
    this.totalDurationMinutes,
    this.mainDurationMinutes,
    this.napDurationMinutes,
    this.timeInBedMinutes,
    this.efficiencyPercent,
    this.stages = const SleepStagesSummary(),
    this.avgHeartRate,
    this.napCount,
  });

  final List<SleepSessionInput> sessions;
  final DateTime? minStartTime;
  final DateTime? maxEndTime;
  final double? totalDurationMinutes;
  final double? mainDurationMinutes;
  final double? napDurationMinutes;
  final double? timeInBedMinutes;
  final double? efficiencyPercent;
  final SleepStagesSummary stages;
  final double? avgHeartRate;
  final int? napCount;
}

class SleepSummaryResult {
  const SleepSummaryResult({
    required this.startTime,
    required this.endTime,
    required this.zoneOffset,
    required this.totalDurationMinutes,
    required this.stages,
    required this.interruptionsCount,
    required this.avgHeartRateBpm,
    required this.napCount,
    required this.napDurationMinutes,
  });

  final DateTime? startTime;
  final DateTime? endTime;
  final Duration? zoneOffset;
  final double? totalDurationMinutes;
  final SleepStagesSummary? stages;
  final int? interruptionsCount;
  final int? avgHeartRateBpm;
  final int? napCount;
  final double? napDurationMinutes;
}

/// Significant awakenings across the day's main sleeps; `null` without a main
/// sleep or a usable timeline.
int? sleepInterruptionsCount(List<SleepSessionInput> sessions) {
  final mainSessions = sessions.where((s) => !s.isNap).toList(growable: false);
  if (mainSessions.isEmpty) return null;
  var count = 0;
  for (final session in mainSessions) {
    final durations = sleepAwakenings(session.stages ?? const []);
    if (durations == null) return null;
    count += significantAwakenings(durations);
  }
  return count;
}

/// Composes a daily sleep summary (main sleep bounds, total duration, stage
/// presence, interruptions, rounded average heart rate).
SleepSummaryResult buildSleepSummary(SleepSummaryInput input) {
  final sessions = input.sessions;
  final mainSessions = sessions.where((s) => !s.isNap).toList(growable: false);
  SleepSessionInput? longestMain;
  var longestDuration = -1.0;
  for (final session in mainSessions) {
    final duration = session.durationMinutes ?? 0;
    if (duration > longestDuration) {
      longestDuration = duration;
      longestMain = session;
    }
  }

  final mainMinutes = input.mainDurationMinutes;
  final napMinutes = input.napDurationMinutes;
  final totalDuration = mainMinutes != null || napMinutes != null
      ? (mainMinutes ?? 0) + (napMinutes ?? 0)
      : null;
  final stages = input.stages.hasStageData ? input.stages : null;
  final avgHr = input.avgHeartRate?.round();

  return SleepSummaryResult(
    startTime: longestMain?.startTime ?? input.minStartTime,
    endTime: longestMain?.endTime ?? input.maxEndTime,
    zoneOffset: longestMain?.zoneOffset,
    totalDurationMinutes: totalDuration,
    stages: stages,
    interruptionsCount: sleepInterruptionsCount(sessions),
    avgHeartRateBpm: avgHr,
    napCount: input.napCount,
    napDurationMinutes: napMinutes,
  );
}

class HeartRateStats {
  const HeartRateStats({required this.avgBpm, this.maxBpm, this.minBpm});

  final double? avgBpm;
  final double? maxBpm;
  final double? minBpm;
}

class IntensityMinutes {
  const IntensityMinutes({
    required this.light,
    required this.moderate,
    required this.vigorous,
  });

  final int light;
  final int moderate;
  final int vigorous;
}

class ActivitySummaryInput {
  const ActivitySummaryInput({
    this.stepsSum,
    this.distanceSumMeters,
    this.flightsClimbedSum,
    this.elevationMeters,
    this.activeEnergySum,
    this.basalEnergySum,
    this.totalEnergySum,
    this.providerActiveTimeMinutes,
    this.stepThresholdActiveMinutes,
    this.sedentaryMinutes,
    this.hrAvg,
    this.hrMax,
    this.hrMin,
    this.intensityLight,
    this.intensityModerate,
    this.intensityVigorous,
  });

  final double? stepsSum;
  final double? distanceSumMeters;
  final double? flightsClimbedSum;
  final double? elevationMeters;
  final double? activeEnergySum;
  final double? basalEnergySum;
  final double? totalEnergySum;
  final double? providerActiveTimeMinutes;
  final double? stepThresholdActiveMinutes;
  final double? sedentaryMinutes;
  final double? hrAvg;
  final double? hrMax;
  final double? hrMin;
  final double? intensityLight;
  final double? intensityModerate;
  final double? intensityVigorous;
}

class ActivitySummaryResult {
  const ActivitySummaryResult({
    this.steps,
    this.distanceMeters,
    this.floorsClimbed,
    this.elevationMeters,
    this.activeCaloriesKcal,
    this.totalCaloriesKcal,
    this.activeMinutes,
    this.sedentaryMinutes,
    this.intensityMinutes,
    this.heartRate,
  });

  final double? steps;
  final double? distanceMeters;
  final int? floorsClimbed;
  final double? elevationMeters;
  final double? activeCaloriesKcal;
  final double? totalCaloriesKcal;
  final double? activeMinutes;
  final double? sedentaryMinutes;
  final IntensityMinutes? intensityMinutes;
  final HeartRateStats? heartRate;
}

/// Applies the daily activity summary derivation rules: floors prefer
/// flights_climbed and otherwise fall back to elevation / 3.0; total calories
/// fall back to active + basal; active minutes prefer provider-reported time
/// over the step-threshold heuristic; heart-rate stats require an average.
ActivitySummaryResult buildActivitySummary(ActivitySummaryInput input) {
  final flights = input.flightsClimbedSum;
  final elevation = input.elevationMeters;
  final int? floors;
  if (flights != null) {
    floors = flights.toInt();
  } else if (elevation != null && elevation > 0) {
    floors = (elevation / metersPerFloor).toInt();
  } else {
    floors = null;
  }

  final activeCal = input.activeEnergySum;
  final basalCal = input.basalEnergySum;
  final totalCal =
      input.totalEnergySum ??
      (activeCal != null && basalCal != null ? activeCal + basalCal : null);

  final activeMinutes =
      input.providerActiveTimeMinutes ?? input.stepThresholdActiveMinutes;

  final hasIntensity =
      input.intensityLight != null ||
      input.intensityModerate != null ||
      input.intensityVigorous != null;
  final intensity = hasIntensity
      ? IntensityMinutes(
          light: input.intensityLight?.toInt() ?? 0,
          moderate: input.intensityModerate?.toInt() ?? 0,
          vigorous: input.intensityVigorous?.toInt() ?? 0,
        )
      : null;

  final hrAvg = input.hrAvg;
  final heartRate = hrAvg == null
      ? null
      : HeartRateStats(avgBpm: hrAvg, maxBpm: input.hrMax, minBpm: input.hrMin);

  return ActivitySummaryResult(
    steps: input.stepsSum,
    distanceMeters: input.distanceSumMeters,
    floorsClimbed: floors,
    elevationMeters: elevation,
    activeCaloriesKcal: activeCal,
    totalCaloriesKcal: totalCal,
    activeMinutes: activeMinutes,
    sedentaryMinutes: input.sedentaryMinutes,
    intensityMinutes: intensity,
    heartRate: heartRate,
  );
}
