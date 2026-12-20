import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/health_data/domain/health/summaries.dart';
import 'package:luminous/features/health_data/domain/sleep/sleep_stages_analysis.dart';

SleepStageInterval _stage(
  SleepStageType stage,
  int startMinute,
  int endMinute,
) {
  final base = DateTime.utc(2026, 1, 1, 23);
  return SleepStageInterval(
    stage: stage,
    startTime: base.add(Duration(minutes: startMinute)),
    endTime: base.add(Duration(minutes: endMinute)),
  );
}

void main() {
  group('heart rate zones', () {
    test(
      'max HR falls back to default and computes from age with birthday',
      () {
        expect(calculateMaxHeartRate(), 190);
        expect(
          calculateMaxHeartRate(
            birthDate: DateTime(1990, 6, 1),
            referenceDate: DateTime(2026, 6, 26),
          ),
          220 - 36,
        );
        expect(
          calculateMaxHeartRate(
            birthDate: DateTime(1990, 12, 31),
            referenceDate: DateTime(2026, 6, 26),
          ),
          220 - 35,
        );
      },
    );

    test('clamps max HR to at least 100', () {
      expect(
        calculateMaxHeartRate(
          birthDate: DateTime(1900, 1, 1),
          referenceDate: DateTime(2026, 1, 1),
        ),
        100,
      );
    });

    test('thresholds follow the 50/63/76/93 percent bands', () {
      final thresholds = heartRateZoneThresholds(190);
      expect(thresholds.lightMin, 95);
      expect(thresholds.lightMax, 119);
      expect(thresholds.moderateMax, 144);
      expect(thresholds.vigorousMax, 176);
    });

    test('classifies readings into bands and rejects out-of-range values', () {
      final thresholds = heartRateZoneThresholds(190);
      expect(heartRateZoneFor(94, thresholds), isNull);
      expect(heartRateZoneFor(95, thresholds), HeartRateZone.light);
      expect(heartRateZoneFor(119, thresholds), HeartRateZone.light);
      expect(heartRateZoneFor(120, thresholds), HeartRateZone.moderate);
      expect(heartRateZoneFor(144, thresholds), HeartRateZone.moderate);
      expect(heartRateZoneFor(145, thresholds), HeartRateZone.vigorous);
      expect(heartRateZoneFor(176, thresholds), HeartRateZone.vigorous);
      expect(heartRateZoneFor(177, thresholds), isNull);
    });
  });

  group('sleep summary composition', () {
    test(
      'interruptions count sums significant awakenings across main sleeps',
      () {
        final sessions = <SleepSessionInput>[
          SleepSessionInput(
            startTime: DateTime.utc(2026, 1, 1, 23),
            endTime: DateTime.utc(2026, 1, 2, 7),
            isNap: false,
            durationMinutes: 480,
            stages: [
              _stage(SleepStageType.light, 0, 60),
              _stage(SleepStageType.awake, 60, 70),
              _stage(SleepStageType.deep, 70, 130),
              _stage(SleepStageType.awake, 130, 133),
              _stage(SleepStageType.light, 133, 160),
              _stage(SleepStageType.awake, 160, 170),
              _stage(SleepStageType.light, 170, 200),
            ],
          ),
          SleepSessionInput(
            startTime: DateTime.utc(2026, 1, 2, 8),
            endTime: DateTime.utc(2026, 1, 2, 9),
            isNap: true,
            durationMinutes: 60,
            stages: [
              _stage(SleepStageType.light, 0, 10),
              _stage(SleepStageType.awake, 10, 30),
              _stage(SleepStageType.light, 30, 60),
            ],
          ),
        ];
        // Two awakenings > 5 min in the main sleep; the nap is ignored.
        expect(sleepInterruptionsCount(sessions), 2);
      },
    );

    test('interruptions are null without main sleep or usable timeline', () {
      expect(sleepInterruptionsCount(const []), isNull);
      expect(
        sleepInterruptionsCount([
          SleepSessionInput(
            startTime: DateTime.utc(2026, 1, 2, 8),
            endTime: DateTime.utc(2026, 1, 2, 9),
            isNap: true,
          ),
        ]),
        isNull,
      );
      expect(
        sleepInterruptionsCount([
          SleepSessionInput(
            startTime: DateTime.utc(2026, 1, 1, 23),
            endTime: DateTime.utc(2026, 1, 2, 7),
            isNap: false,
            stages: const [],
          ),
        ]),
        isNull,
      );
    });

    test('composes main sleep bounds, total duration, stages and avg HR', () {
      final mainStart = DateTime.utc(2026, 1, 1, 23);
      final mainEnd = DateTime.utc(2026, 1, 2, 7);
      final result = buildSleepSummary(
        SleepSummaryInput(
          sessions: [
            SleepSessionInput(
              startTime: mainStart,
              endTime: mainEnd,
              isNap: false,
              durationMinutes: 480,
              zoneOffset: const Duration(hours: 2),
              stages: [_stage(SleepStageType.light, 0, 60)],
            ),
            SleepSessionInput(
              startTime: DateTime.utc(2026, 1, 2, 13),
              endTime: DateTime.utc(2026, 1, 2, 14),
              isNap: true,
              durationMinutes: 60,
            ),
          ],
          minStartTime: mainStart,
          maxEndTime: DateTime.utc(2026, 1, 2, 14),
          mainDurationMinutes: 480,
          napDurationMinutes: 60,
          stages: const SleepStagesSummary(deepMinutes: 80, lightMinutes: 200),
          avgHeartRate: 61.6,
          napCount: 1,
        ),
      );
      expect(result.startTime, mainStart);
      expect(result.endTime, mainEnd);
      expect(result.zoneOffset, const Duration(hours: 2));
      expect(result.totalDurationMinutes, 540);
      expect(result.stages?.deepMinutes, 80);
      expect(result.avgHeartRateBpm, 62);
      expect(result.napCount, 1);
      expect(result.interruptionsCount, 0);
    });

    test('hides stages when every field is missing', () {
      final result = buildSleepSummary(const SleepSummaryInput(sessions: []));
      expect(result.stages, isNull);
      expect(result.totalDurationMinutes, isNull);
      expect(result.avgHeartRateBpm, isNull);
    });
  });

  group('activity summary derivation', () {
    test(
      'falls back from flights and elevation, active/basal, provider active time',
      () {
        final result = buildActivitySummary(
          const ActivitySummaryInput(
            stepsSum: 8420,
            distanceSumMeters: 6000,
            elevationMeters: 100,
            activeEnergySum: 300,
            basalEnergySum: 1500,
            providerActiveTimeMinutes: 46,
            stepThresholdActiveMinutes: 30,
            sedentaryMinutes: 120,
            hrAvg: 72,
            hrMax: 140,
            hrMin: 50,
            intensityLight: 20,
            intensityModerate: 10,
            intensityVigorous: 5,
          ),
        );
        expect(result.floorsClimbed, 33);
        expect(result.totalCaloriesKcal, 1800);
        expect(result.activeMinutes, 46);
        expect(result.heartRate?.avgBpm, 72);
        expect(result.intensityMinutes?.vigorous, 5);
      },
    );

    test(
      'prefers flights_climbed, explicit total calories and hides missing HR',
      () {
        final result = buildActivitySummary(
          const ActivitySummaryInput(
            flightsClimbedSum: 12,
            elevationMeters: 900,
            activeEnergySum: 300,
            basalEnergySum: 1500,
            totalEnergySum: 2000,
            stepThresholdActiveMinutes: 18,
            hrMax: 150,
          ),
        );
        expect(result.floorsClimbed, 12);
        expect(result.totalCaloriesKcal, 2000);
        expect(result.activeMinutes, 18);
        expect(result.heartRate, isNull);
        expect(result.intensityMinutes, isNull);
      },
    );

    test('leaves totals null when inputs are missing', () {
      final result = buildActivitySummary(const ActivitySummaryInput());
      expect(result.floorsClimbed, isNull);
      expect(result.totalCaloriesKcal, isNull);
      expect(result.activeMinutes, isNull);
    });
  });
}
