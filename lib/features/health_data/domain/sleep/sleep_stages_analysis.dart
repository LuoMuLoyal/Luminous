// Ported from the-momentum/open-wearables (MIT License).
// Source: backend/app/utils/sleep_stages.py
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
// Adapted for Luminous: Pydantic SleepStage/SleepStageType replaced with pure
// Dart enums + interval DTOs; DB/FastAPI plumbing omitted. Rules unchanged.

/// An awakening longer than this counts as significant in sleep summaries.
const double significantWakeThresholdMinutes = 5.0;

/// Sleep stages reported by health providers.
enum SleepStageType { awake, rem, light, deep, inBed, sleeping, unknown }

/// Compatibility parser for provider stage strings.
SleepStageType parseSleepStageType(String raw) {
  return switch (raw.trim().toLowerCase()) {
    'awake' => SleepStageType.awake,
    'rem' => SleepStageType.rem,
    'light' => SleepStageType.light,
    'deep' => SleepStageType.deep,
    'in_bed' || 'inbed' => SleepStageType.inBed,
    'sleeping' => SleepStageType.sleeping,
    'unknown' => SleepStageType.unknown,
    _ => SleepStageType.unknown,
  };
}

const Set<SleepStageType> _asleepStages = <SleepStageType>{
  SleepStageType.sleeping,
  SleepStageType.light,
  SleepStageType.deep,
  SleepStageType.rem,
};

const Set<SleepStageType> _phaseStages = <SleepStageType>{
  SleepStageType.light,
  SleepStageType.deep,
  SleepStageType.rem,
};

/// One dated sleep-stage interval.
class SleepStageInterval {
  const SleepStageInterval({
    required this.stage,
    required this.startTime,
    required this.endTime,
  });

  final SleepStageType stage;
  final DateTime startTime;
  final DateTime endTime;

  double get durationMinutes => endTime.difference(startTime).inSeconds / 60.0;

  SleepStageInterval copyWith({DateTime? startTime, DateTime? endTime}) {
    return SleepStageInterval(
      stage: stage,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

/// Whether a hypnogram measures the light/deep/rem phases, and whether it
/// measures awake time.
({bool hasPhases, bool measuredAwake}) measuredSleepStages(
  Iterable<SleepStageInterval> stages,
) {
  final kinds = stages.map((s) => s.stage).toSet();
  final hasPhases = kinds.any(_phaseStages.contains);
  return (
    hasPhases: hasPhases,
    measuredAwake: hasPhases || kinds.contains(SleepStageType.awake),
  );
}

/// Minutes of each awakening between falling asleep and the final wake-up;
/// `null` without a sleep stage.
List<double>? sleepAwakenings(List<SleepStageInterval> stages) {
  final clipped = <SleepStageInterval>[];
  final sorted = [...stages]
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  for (final stage in sorted) {
    if (!_asleepStages.contains(stage.stage) &&
        stage.stage != SleepStageType.awake) {
      continue;
    }
    final start =
        clipped.isNotEmpty && clipped.last.endTime.isAfter(stage.startTime)
        ? clipped.last.endTime
        : stage.startTime;
    if (start.isBefore(stage.endTime)) {
      clipped.add(stage.copyWith(startTime: start));
    }
  }
  final asleepIndexes = <int>[
    for (var i = 0; i < clipped.length; i++)
      if (_asleepStages.contains(clipped[i].stage)) i,
  ];
  if (asleepIndexes.isEmpty) return null;
  final first = asleepIndexes.first;
  final last = asleepIndexes.last;
  final minutes = <double>[];
  DateTime? awakeUntil;
  for (var i = first; i <= last; i++) {
    final stage = clipped[i];
    if (stage.stage != SleepStageType.awake) {
      awakeUntil = null;
      continue;
    }
    final duration = stage.durationMinutes;
    if (awakeUntil != null && stage.startTime == awakeUntil) {
      minutes[minutes.length - 1] += duration;
    } else {
      minutes.add(duration);
    }
    awakeUntil = stage.endTime;
  }
  return minutes;
}

/// How many awakenings last longer than the significant-wake threshold.
int significantAwakenings(List<double> awakeningDurations) {
  return awakeningDurations
      .where((minutes) => minutes > significantWakeThresholdMinutes)
      .length;
}
