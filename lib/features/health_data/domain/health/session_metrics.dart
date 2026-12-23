// Ported from chathushkaimasara/My-Workouts (MIT License).
// Source: lib/data/health_sync_service.dart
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
// Adapted for Luminous: `flutter` / `health` plugin / method-channel plumbing
// removed; HealthSyncService statics rewritten as pure Dart DTO helpers. The
// aggregation rules (time-weighted overlap, 24-point heart-rate downsampling,
// merged workout active minutes, threshold fallbacks, watch-workout
// extraction) are preserved. `HealthSessionMetrics` also projects the results
// onto Lucent activity-record payloads.

import 'dart:math' as math;

enum HealthSyncMetricKind {
  heartRate,
  activeCalories,
  totalCalories,
  steps,
  distanceMeters,
  workout,
  weightKg,
  heightMeters,
}

/// Platform-independent sample DTO so aggregation and smartwatch attribution
/// run in pure Dart without device IPC.
class HealthSyncSample {
  const HealthSyncSample({
    required this.kind,
    required this.numericValue,
    required this.startTime,
    required this.endTime,
    required this.sourceName,
    this.sourceId,
    this.uuid,
    this.workoutActivityType,
    this.workoutCalories,
    this.workoutDistanceMeters,
    this.workoutSteps,
  });

  final HealthSyncMetricKind kind;
  final double numericValue;
  final DateTime startTime;
  final DateTime endTime;
  final String sourceName;
  final String? sourceId;
  final String? uuid;
  final String? workoutActivityType;
  final double? workoutCalories;
  final double? workoutDistanceMeters;
  final int? workoutSteps;
}

class HealthSessionMetrics {
  const HealthSessionMetrics({
    this.avgHeartRate,
    this.minHeartRate,
    this.maxHeartRate,
    this.heartRateSamples = const <int>[],
    this.activeCalories,
    this.totalCalories,
    this.activeMinutes,
    this.steps,
    this.distanceMeters,
    this.sourceName,
    this.activityType,
    this.syncedAt,
  });

  factory HealthSessionMetrics.fromJson(Map<String, dynamic> json) {
    return HealthSessionMetrics(
      avgHeartRate: (json['avgHeartRate'] as num?)?.toInt(),
      minHeartRate: (json['minHeartRate'] as num?)?.toInt(),
      maxHeartRate: (json['maxHeartRate'] as num?)?.toInt(),
      heartRateSamples: (json['heartRateSamples'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(growable: false),
      activeCalories: (json['activeCalories'] as num?)?.toInt(),
      totalCalories: (json['totalCalories'] as num?)?.toInt(),
      activeMinutes: (json['activeMinutes'] as num?)?.toInt(),
      steps: (json['steps'] as num?)?.toInt(),
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      sourceName: json['sourceName']?.toString(),
      activityType: json['activityType']?.toString(),
      syncedAt: json['syncedAt'] == null
          ? null
          : DateTime.tryParse(json['syncedAt'].toString()),
    );
  }

  final int? avgHeartRate;
  final int? minHeartRate;
  final int? maxHeartRate;
  final List<int> heartRateSamples;
  final int? activeCalories;
  final int? totalCalories;
  final int? activeMinutes;
  final int? steps;
  final double? distanceMeters;
  final String? sourceName;
  final String? activityType;
  final DateTime? syncedAt;

  bool get hasMetrics =>
      avgHeartRate != null ||
      activeCalories != null ||
      totalCalories != null ||
      activeMinutes != null ||
      steps != null ||
      (distanceMeters != null && distanceMeters! > 0);

  int? get displayCalories => activeCalories ?? totalCalories;

  /// Projects the session onto Lucent `record` activity payloads
  /// (`activityType` / `value` / `unit`). Calories have no activity payload
  /// slot in the record contract and are intentionally omitted.
  List<Map<String, Object>> toActivityPayloads() {
    final payloads = <Map<String, Object>>[];
    final minutes = activeMinutes;
    if (minutes != null && minutes > 0) {
      payloads.add(<String, Object>{
        'activityType': 'exerciseTime',
        'value': minutes,
        'unit': 'min',
      });
    }
    final stepCount = steps;
    if (stepCount != null && stepCount > 0) {
      payloads.add(<String, Object>{
        'activityType': 'steps',
        'value': stepCount,
        'unit': 'count',
      });
    }
    final distance = distanceMeters;
    if (distance != null && distance > 0) {
      payloads.add(<String, Object>{
        'activityType': 'distance',
        'value': distance,
        'unit': 'm',
      });
    }
    return payloads;
  }

  Map<String, dynamic> toJson() {
    final synced = syncedAt;
    return <String, dynamic>{
      if (avgHeartRate != null) 'avgHeartRate': avgHeartRate,
      if (minHeartRate != null) 'minHeartRate': minHeartRate,
      if (maxHeartRate != null) 'maxHeartRate': maxHeartRate,
      if (heartRateSamples.isNotEmpty) 'heartRateSamples': heartRateSamples,
      if (activeCalories != null) 'activeCalories': activeCalories,
      if (totalCalories != null) 'totalCalories': totalCalories,
      if (activeMinutes != null) 'activeMinutes': activeMinutes,
      if (steps != null) 'steps': steps,
      if (distanceMeters != null) 'distanceMeters': distanceMeters,
      if (sourceName != null) 'sourceName': sourceName,
      if (activityType != null) 'activityType': activityType,
      if (synced != null) 'syncedAt': synced.toIso8601String(),
    };
  }
}

/// Lightweight immutable range helper.
class HealthTimeWindow {
  const HealthTimeWindow({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class WatchWorkoutCandidate {
  const WatchWorkoutCandidate({
    required this.id,
    required this.activityTitle,
    required this.startTime,
    required this.endTime,
    required this.metrics,
  });

  final String id;
  final String activityTitle;
  final DateTime startTime;
  final DateTime endTime;
  final HealthSessionMetrics metrics;
}

class WatchRunCandidate {
  const WatchRunCandidate({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.calories,
    required this.usedGps,
    required this.locationLabel,
    required this.metrics,
  });

  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds;
  final double distanceMeters;
  final int calories;
  final bool usedGps;
  final String locationLabel;
  final HealthSessionMetrics metrics;
}

/// Map raw Health Connect metrics onto a single logged workout or run interval
/// `[windowStart, windowEnd]`.
HealthSessionMetrics aggregateHealthSessionMetrics({
  required List<HealthSyncSample> samples,
  required DateTime windowStart,
  required DateTime windowEnd,
  DateTime Function()? clock,
}) {
  final effectiveEnd = windowEnd.isAfter(windowStart)
      ? windowEnd
      : windowStart.add(const Duration(seconds: 60));

  final windowMinutes = math.max(
    1,
    (effectiveEnd.difference(windowStart).inSeconds / 60.0).ceil(),
  );
  final hrStart = windowStart.subtract(const Duration(seconds: 60));
  final hrEnd = effectiveEnd.add(const Duration(seconds: 60));
  final workoutSearchStart = windowStart.subtract(const Duration(minutes: 5));
  final workoutSearchEnd = effectiveEnd.add(const Duration(minutes: 5));

  final sourceWeights = <String, int>{};
  void recordSource(String source, {int weight = 1}) {
    final clean = source.trim();
    if (clean.isEmpty) return;
    sourceWeights[clean] = (sourceWeights[clean] ?? 0) + weight;
  }

  // 1. Heart Rate samples + 24-point sparkline downsampling
  final hrSamples =
      samples
          .where(
            (s) =>
                s.kind == HealthSyncMetricKind.heartRate &&
                !s.endTime.isBefore(hrStart) &&
                !s.startTime.isAfter(hrEnd) &&
                s.numericValue >= 30 &&
                s.numericValue <= 240,
          )
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  int? avgHr;
  int? minHr;
  int? maxHr;
  List<int> compactedHr = const <int>[];
  if (hrSamples.isNotEmpty) {
    var hrSum = 0;
    var lo = 999;
    var hi = 0;
    for (final sample in hrSamples) {
      final bpm = sample.numericValue.round();
      hrSum += bpm;
      if (bpm < lo) lo = bpm;
      if (bpm > hi) hi = bpm;
      recordSource(sample.sourceName, weight: 2);
    }
    avgHr = (hrSum / hrSamples.length).round();
    minHr = lo;
    maxHr = hi;
    if (hrSamples.length <= 24) {
      compactedHr = hrSamples
          .map((e) => e.numericValue.round())
          .toList(growable: false);
    } else {
      compactedHr = List<int>.generate(24, (i) {
        final idx = ((i * (hrSamples.length - 1)) / 23).round();
        return hrSamples[idx].numericValue.round();
      }, growable: false);
    }
  }

  // 2. Time-weighted overlap sum for interval-based numeric series
  double overlapSum(HealthSyncMetricKind kind) {
    var total = 0.0;
    for (final sample in samples) {
      if (sample.kind != kind) continue;
      final durMs = sample.endTime.difference(sample.startTime).inMilliseconds;
      if (durMs <= 0) {
        if (!sample.startTime.isBefore(windowStart) &&
            !sample.startTime.isAfter(effectiveEnd)) {
          total += sample.numericValue;
          recordSource(sample.sourceName);
        }
      } else {
        final overlapStart = sample.startTime.isAfter(windowStart)
            ? sample.startTime
            : windowStart;
        final overlapEnd = sample.endTime.isBefore(effectiveEnd)
            ? sample.endTime
            : effectiveEnd;
        final overlapMs = overlapEnd.difference(overlapStart).inMilliseconds;
        if (overlapMs > 0) {
          total += sample.numericValue * (overlapMs / durMs);
          recordSource(sample.sourceName);
        }
      }
    }
    return total;
  }

  final activeCalRaw = overlapSum(HealthSyncMetricKind.activeCalories);
  final totalCalRaw = overlapSum(HealthSyncMetricKind.totalCalories);
  final stepsRaw = overlapSum(HealthSyncMetricKind.steps);
  final distRaw = overlapSum(HealthSyncMetricKind.distanceMeters);

  // 3. Overlapping WORKOUT sessions (for watch activity label & totals)
  final matchedWorkouts = samples
      .where(
        (s) =>
            s.kind == HealthSyncMetricKind.workout &&
            !s.endTime.isBefore(workoutSearchStart) &&
            !s.startTime.isAfter(workoutSearchEnd),
      )
      .toList();

  var workoutCaloriesSum = 0.0;
  var workoutDistSum = 0.0;
  var workoutStepsSum = 0;
  String? activityTypeLabel;
  final workoutRanges = <HealthTimeWindow>[];

  for (final workout in matchedWorkouts) {
    recordSource(workout.sourceName, weight: 5);
    activityTypeLabel ??= formatWorkoutActivityType(
      workout.workoutActivityType,
    );
    final workoutCalories = workout.workoutCalories;
    if (workoutCalories != null && workoutCalories > 0) {
      workoutCaloriesSum += workoutCalories;
    }
    final workoutDistance = workout.workoutDistanceMeters;
    if (workoutDistance != null && workoutDistance > 0) {
      workoutDistSum += workoutDistance;
    }
    final workoutSteps = workout.workoutSteps;
    if (workoutSteps != null && workoutSteps > 0) {
      workoutStepsSum += workoutSteps;
    }
    final clippedStart = workout.startTime.isAfter(windowStart)
        ? workout.startTime
        : windowStart;
    final clippedEnd = workout.endTime.isBefore(effectiveEnd)
        ? workout.endTime
        : effectiveEnd;
    if (clippedEnd.isAfter(clippedStart)) {
      workoutRanges.add(HealthTimeWindow(start: clippedStart, end: clippedEnd));
    }
  }

  final int? activeCalories = activeCalRaw > 0.5
      ? activeCalRaw.round()
      : (workoutCaloriesSum > 0.5 ? workoutCaloriesSum.round() : null);
  final int? totalCalories = totalCalRaw > 0.5 ? totalCalRaw.round() : null;
  final int? steps = stepsRaw >= 1
      ? stepsRaw.round()
      : (workoutStepsSum > 0 ? workoutStepsSum : null);
  final double? distanceMeters = distRaw > 1.0
      ? distRaw
      : (workoutDistSum > 1.0 ? workoutDistSum : null);

  // 4. Derive active minutes from merged workout intervals or 1-min buckets
  int? activeMinutes;
  if (workoutRanges.isNotEmpty) {
    workoutRanges.sort((a, b) => a.start.compareTo(b.start));
    final merged = <HealthTimeWindow>[workoutRanges.first];
    for (var i = 1; i < workoutRanges.length; i++) {
      final last = merged.last;
      final cur = workoutRanges[i];
      if (!cur.start.isAfter(last.end)) {
        merged[merged.length - 1] = HealthTimeWindow(
          start: last.start,
          end: cur.end.isAfter(last.end) ? cur.end : last.end,
        );
      } else {
        merged.add(cur);
      }
    }
    final mergedSec = merged.fold<int>(
      0,
      (sum, range) => sum + range.end.difference(range.start).inSeconds,
    );
    if (mergedSec > 0) {
      activeMinutes = math.max(1, (mergedSec / 60.0).round());
      if (activeMinutes > windowMinutes) activeMinutes = windowMinutes;
      if (activeMinutes < 1) activeMinutes = 1;
    }
  }

  if (activeMinutes == null) {
    final bucketCount = math.min(windowMinutes, 600);
    var activeBuckets = 0;
    for (var m = 0; m < bucketCount; m++) {
      final bucketStart = windowStart.add(Duration(minutes: m));
      final bucketEnd = m == bucketCount - 1
          ? effectiveEnd
          : bucketStart.add(const Duration(minutes: 1));
      var bucketActive = false;

      for (final sample in hrSamples) {
        if (!sample.endTime.isBefore(bucketStart) &&
            !sample.startTime.isAfter(bucketEnd) &&
            sample.numericValue >= 90) {
          bucketActive = true;
          break;
        }
      }
      if (!bucketActive) {
        var calInMin = 0.0;
        var stepsInMin = 0.0;
        for (final sample in samples) {
          if (sample.kind != HealthSyncMetricKind.activeCalories &&
              sample.kind != HealthSyncMetricKind.steps) {
            continue;
          }
          final durMs = sample.endTime
              .difference(sample.startTime)
              .inMilliseconds;
          var fraction = 0.0;
          if (durMs <= 0) {
            if (!sample.startTime.isBefore(bucketStart) &&
                sample.startTime.isBefore(bucketEnd)) {
              fraction = 1.0;
            }
          } else {
            final overlapStart = sample.startTime.isAfter(bucketStart)
                ? sample.startTime
                : bucketStart;
            final overlapEnd = sample.endTime.isBefore(bucketEnd)
                ? sample.endTime
                : bucketEnd;
            final overlapMs = overlapEnd
                .difference(overlapStart)
                .inMilliseconds;
            if (overlapMs > 0) fraction = overlapMs / durMs;
          }
          if (fraction > 0) {
            if (sample.kind == HealthSyncMetricKind.activeCalories) {
              calInMin += sample.numericValue * fraction;
            } else {
              stepsInMin += sample.numericValue * fraction;
            }
          }
        }
        if (calInMin >= 1.5 || stepsInMin >= 25) {
          bucketActive = true;
        }
      }
      if (bucketActive) activeBuckets++;
    }
    if (activeBuckets > 0) {
      activeMinutes = activeBuckets;
    } else if ((activeCalories != null && activeCalories >= 5) ||
        (avgHr != null && avgHr >= 80)) {
      activeMinutes = 1;
    }
  }

  String? bestSource;
  if (sourceWeights.isNotEmpty) {
    var bestEntry = sourceWeights.entries.first;
    for (final entry in sourceWeights.entries.skip(1)) {
      if (entry.value > bestEntry.value) {
        bestEntry = entry;
      }
    }
    bestSource = bestEntry.key;
  }

  return HealthSessionMetrics(
    avgHeartRate: avgHr,
    minHeartRate: minHr,
    maxHeartRate: maxHr,
    heartRateSamples: compactedHr,
    activeCalories: activeCalories,
    totalCalories: totalCalories,
    activeMinutes: activeMinutes,
    steps: steps,
    distanceMeters: distanceMeters,
    sourceName: bestSource,
    activityType: activityTypeLabel,
    syncedAt: clock?.call() ?? DateTime.now(),
  );
}

bool isRunningActivityType(String? rawType) {
  if (rawType == null) return false;
  final clean = rawType.trim().toUpperCase();
  return clean == 'RUNNING' ||
      clean == 'RUNNING_TREADMILL' ||
      clean == 'WALKING' ||
      clean == 'WALKING_TREADMILL' ||
      clean == 'HIKING' ||
      clean == 'TRACK_AND_FIELD';
}

/// Build importable smartwatch runs from running-category workout records in
/// [samples] that do not overlap any window in [existingRunWindows].
List<WatchRunCandidate> extractUnmatchedWatchRuns({
  required List<HealthSyncSample> samples,
  required List<HealthTimeWindow> existingRunWindows,
  DateTime Function()? clock,
}) {
  final results = <WatchRunCandidate>[];
  final runWorkouts =
      samples
          .where(
            (s) =>
                s.kind == HealthSyncMetricKind.workout &&
                isRunningActivityType(s.workoutActivityType) &&
                s.endTime.difference(s.startTime).inSeconds >= 30,
          )
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));

  for (final workout in runWorkouts) {
    final overlaps = existingRunWindows.any((window) {
      final padStart = window.start.subtract(const Duration(minutes: 5));
      final padEnd = window.end.add(const Duration(minutes: 5));
      return !workout.endTime.isBefore(padStart) &&
          !workout.startTime.isAfter(padEnd);
    });
    if (overlaps) continue;

    final metrics = aggregateHealthSessionMetrics(
      samples: samples,
      windowStart: workout.startTime,
      windowEnd: workout.endTime,
      clock: clock,
    );
    final uuid = workout.uuid;
    final idSeed = (uuid != null && uuid.isNotEmpty)
        ? uuid
        : '${workout.startTime.millisecondsSinceEpoch}_'
              '${workout.endTime.millisecondsSinceEpoch}';
    final distM =
        metrics.distanceMeters ?? workout.workoutDistanceMeters ?? 0.0;
    final kcal =
        metrics.displayCalories ?? workout.workoutCalories?.round() ?? 0;

    results.add(
      WatchRunCandidate(
        id: 'hc_run_$idSeed',
        title:
            formatWorkoutActivityType(workout.workoutActivityType) ??
            'Watch Run',
        startTime: workout.startTime,
        endTime: workout.endTime,
        durationSeconds: math.max(
          1,
          workout.endTime.difference(workout.startTime).inSeconds,
        ),
        distanceMeters: distM,
        calories: kcal,
        usedGps: distM >= 5.0,
        locationLabel: metrics.sourceName ?? workout.sourceName,
        metrics: metrics,
      ),
    );
  }
  return results;
}

/// Build importable smartwatch workout candidates from non-running workout
/// records in [samples] that do not overlap any window in
/// [existingSessionWindows].
List<WatchWorkoutCandidate> extractUnmatchedWatchWorkouts({
  required List<HealthSyncSample> samples,
  required List<HealthTimeWindow> existingSessionWindows,
  DateTime Function()? clock,
}) {
  final results = <WatchWorkoutCandidate>[];
  final workouts =
      samples
          .where(
            (s) =>
                s.kind == HealthSyncMetricKind.workout &&
                !isRunningActivityType(s.workoutActivityType) &&
                s.endTime.difference(s.startTime).inSeconds >= 60,
          )
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));

  for (final workout in workouts) {
    final overlapsExisting = existingSessionWindows.any((window) {
      final padStart = window.start.subtract(const Duration(minutes: 5));
      final padEnd = window.end.add(const Duration(minutes: 5));
      return !workout.endTime.isBefore(padStart) &&
          !workout.startTime.isAfter(padEnd);
    });
    if (overlapsExisting) continue;

    final metrics = aggregateHealthSessionMetrics(
      samples: samples,
      windowStart: workout.startTime,
      windowEnd: workout.endTime,
      clock: clock,
    );
    final uuid = workout.uuid;
    final idSeed = (uuid != null && uuid.isNotEmpty)
        ? uuid
        : '${workout.startTime.millisecondsSinceEpoch}_'
              '${workout.endTime.millisecondsSinceEpoch}';

    results.add(
      WatchWorkoutCandidate(
        id: 'hc_$idSeed',
        activityTitle:
            formatWorkoutActivityType(workout.workoutActivityType) ??
            'Watch Workout',
        startTime: workout.startTime,
        endTime: workout.endTime,
        metrics: metrics,
      ),
    );
  }
  return results;
}

String formatHealthSourceName(String rawName, {String? sourceId}) {
  final probe = '${rawName.trim()} ${sourceId?.trim() ?? ''}'.toLowerCase();
  if (probe.contains('shealth') || probe.contains('samsung')) {
    return probe.contains('wear') ? 'Galaxy Watch' : 'Samsung Health';
  }
  if (probe.contains('fitbit')) return 'Fitbit';
  if (probe.contains('garmin')) return 'Garmin Connect';
  if (probe.contains('strava')) return 'Strava';
  if (probe.contains('google.android.apps.fitness') ||
      probe.contains('google fit')) {
    return 'Google Fit';
  }
  if (probe.contains('wearable') || probe.contains('wear os')) return 'Wear OS';
  if (probe.contains('polar')) return 'Polar Flow';
  if (probe.contains('suunto')) return 'Suunto';
  if (probe.contains('whoop')) return 'WHOOP';
  if (probe.contains('ouraring') || probe.contains('oura')) return 'Oura Ring';
  if (probe.contains('huami') ||
      probe.contains('zepp') ||
      probe.contains('xiaomi')) {
    return 'Zepp / Mi Fitness';
  }
  if (probe.contains('huawei')) return 'Huawei Health';
  if (probe.contains('apple') && probe.contains('watch')) return 'Apple Watch';

  final trimmed = rawName.trim();
  if (trimmed.isNotEmpty && !trimmed.contains('.')) {
    return trimmed;
  }
  final candidate = trimmed.isNotEmpty ? trimmed : (sourceId ?? '').trim();
  if (candidate.contains('.')) {
    final parts = candidate.split('.').where((p) => p.isNotEmpty).toList();
    if (parts.isNotEmpty) {
      final tail = parts.last;
      return tail[0].toUpperCase() + tail.substring(1);
    }
  }
  return trimmed.isNotEmpty ? trimmed : 'Health Connect';
}

String? formatWorkoutActivityType(String? rawType) {
  if (rawType == null || rawType.trim().isEmpty) return null;
  final clean = rawType.trim().toUpperCase();
  switch (clean) {
    case 'TRADITIONAL_STRENGTH_TRAINING':
    case 'STRENGTH_TRAINING':
      return 'Strength Training';
    case 'WEIGHTLIFTING':
      return 'Weightlifting';
    case 'HIGH_INTENSITY_INTERVAL_TRAINING':
      return 'HIIT';
    case 'RUNNING':
      return 'Running';
    case 'RUNNING_TREADMILL':
      return 'Treadmill Run';
    case 'WALKING':
      return 'Walking';
    case 'BIKING':
    case 'BIKING_STATIONARY':
      return 'Cycling';
    case 'CALISTHENICS':
      return 'Calisthenics';
    case 'OTHER':
      return 'Workout';
    default:
      return clean
          .split('_')
          .where((w) => w.isNotEmpty)
          .map((w) => w[0] + w.substring(1).toLowerCase())
          .join(' ');
  }
}
