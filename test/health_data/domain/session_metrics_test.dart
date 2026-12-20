import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/health_data/domain/health/session_metrics.dart';

void main() {
  group('format helpers', () {
    test('formats wearable and fitness app sources cleanly', () {
      expect(
        formatHealthSourceName('com.sec.android.app.shealth'),
        'Samsung Health',
      );
      expect(
        formatHealthSourceName('com.samsung.android.wear.shealth'),
        'Galaxy Watch',
      );
      expect(
        formatHealthSourceName('com.garmin.android.apps.connectmobile'),
        'Garmin Connect',
      );
      expect(formatHealthSourceName('com.fitbit.FitbitMobile'), 'Fitbit');
      expect(formatHealthSourceName('com.strava'), 'Strava');
      expect(
        formatHealthSourceName('', sourceId: 'com.google.android.apps.fitness'),
        'Google Fit',
      );
    });

    test('formats workout activity types', () {
      expect(
        formatWorkoutActivityType('TRADITIONAL_STRENGTH_TRAINING'),
        'Strength Training',
      );
      expect(
        formatWorkoutActivityType('HIGH_INTENSITY_INTERVAL_TRAINING'),
        'HIIT',
      );
      expect(formatWorkoutActivityType('RUNNING_TREADMILL'), 'Treadmill Run');
      expect(formatWorkoutActivityType('custom_type'), 'Custom Type');
      expect(formatWorkoutActivityType('  '), isNull);
    });

    test('recognizes running activity types', () {
      expect(isRunningActivityType('RUNNING'), isTrue);
      expect(isRunningActivityType('hiking'), isTrue);
      expect(isRunningActivityType('STRENGTH_TRAINING'), isFalse);
      expect(isRunningActivityType(null), isFalse);
    });
  });

  group('aggregateHealthSessionMetrics', () {
    test(
      'maps HR curve, time-weighted calories/steps, active mins, and source',
      () {
        final start = DateTime(2026, 11, 30, 9, 0);
        final end = DateTime(2026, 11, 30, 9, 40);
        final samples = <HealthSyncSample>[
          HealthSyncSample(
            kind: HealthSyncMetricKind.heartRate,
            numericValue: 68,
            startTime: start.subtract(const Duration(minutes: 25)),
            endTime: start.subtract(const Duration(minutes: 25)),
            sourceName: 'Galaxy Watch',
          ),
          for (var i = 0; i < 32; i++)
            HealthSyncSample(
              kind: HealthSyncMetricKind.heartRate,
              numericValue: (110 + (i % 40)).toDouble(),
              startTime: start.add(Duration(minutes: i + 1)),
              endTime: start.add(Duration(minutes: i + 1)),
              sourceName: 'com.sec.android.app.shealth',
            ),
          HealthSyncSample(
            kind: HealthSyncMetricKind.activeCalories,
            numericValue: 400,
            startTime: DateTime(2026, 11, 30, 8, 40),
            endTime: DateTime(2026, 11, 30, 9, 20),
            sourceName: 'com.sec.android.app.shealth',
          ),
          HealthSyncSample(
            kind: HealthSyncMetricKind.activeCalories,
            numericValue: 120,
            startTime: DateTime(2026, 11, 30, 9, 20),
            endTime: DateTime(2026, 11, 30, 9, 38),
            sourceName: 'com.sec.android.app.shealth',
          ),
          HealthSyncSample(
            kind: HealthSyncMetricKind.steps,
            numericValue: 1850,
            startTime: DateTime(2026, 11, 30, 9, 5),
            endTime: DateTime(2026, 11, 30, 9, 35),
            sourceName: 'com.sec.android.app.shealth',
          ),
        ];

        final metrics = aggregateHealthSessionMetrics(
          samples: samples,
          windowStart: start,
          windowEnd: end,
          clock: () => DateTime(2026, 12, 1),
        );

        expect(metrics.hasMetrics, isTrue);
        expect(metrics.minHeartRate, 110);
        expect(metrics.maxHeartRate, 141);
        expect(metrics.avgHeartRate, inInclusiveRange(124, 127));
        expect(metrics.heartRateSamples.length, 24);
        expect(metrics.activeCalories, 320);
        expect(metrics.steps, 1850);
        expect(metrics.activeMinutes, 38);
        expect(metrics.sourceName, 'com.sec.android.app.shealth');
        expect(metrics.syncedAt, DateTime(2026, 12, 1));
      },
    );

    test('downsamples 24 points deterministically for long HR series', () {
      final start = DateTime(2026, 11, 30, 9);
      final samples = <HealthSyncSample>[
        for (var i = 0; i < 25; i++)
          HealthSyncSample(
            kind: HealthSyncMetricKind.heartRate,
            numericValue: (100 + i).toDouble(),
            startTime: start.add(Duration(minutes: i)),
            endTime: start.add(Duration(minutes: i)),
            sourceName: 'Polar Flow',
          ),
      ];
      final metrics = aggregateHealthSessionMetrics(
        samples: samples,
        windowStart: start,
        windowEnd: start.add(const Duration(minutes: 30)),
      );
      expect(metrics.heartRateSamples.length, 24);
      expect(metrics.heartRateSamples.first, 100);
      expect(metrics.heartRateSamples.last, 124);
    });

    test(
      'merges overlapping workout windows and falls back to workout totals',
      () {
        final start = DateTime(2026, 11, 30, 9);
        final end = DateTime(2026, 11, 30, 9, 30);
        final samples = <HealthSyncSample>[
          HealthSyncSample(
            kind: HealthSyncMetricKind.workout,
            numericValue: 0,
            startTime: DateTime(2026, 11, 30, 8, 55),
            endTime: DateTime(2026, 11, 30, 9, 15),
            sourceName: 'Garmin Connect',
            workoutActivityType: 'STRENGTH_TRAINING',
            workoutCalories: 180,
            workoutDistanceMeters: 120,
            workoutSteps: 900,
          ),
          HealthSyncSample(
            kind: HealthSyncMetricKind.workout,
            numericValue: 0,
            startTime: DateTime(2026, 11, 30, 9, 10),
            endTime: DateTime(2026, 11, 30, 9, 20),
            sourceName: 'Garmin Connect',
            workoutActivityType: 'STRENGTH_TRAINING',
            workoutCalories: 70,
            workoutDistanceMeters: 60,
            workoutSteps: 300,
          ),
        ];

        final metrics = aggregateHealthSessionMetrics(
          samples: samples,
          windowStart: start,
          windowEnd: end,
        );

        expect(metrics.activeCalories, 250);
        expect(metrics.steps, 1200);
        expect(metrics.distanceMeters, 180);
        // [9:00, 9:15] union [9:10, 9:20] = 20 minutes.
        expect(metrics.activeMinutes, 20);
        expect(metrics.activityType, 'Strength Training');
        expect(metrics.sourceName, 'Garmin Connect');
      },
    );

    test('short or inverted window still yields a minute-scale session', () {
      final start = DateTime(2026, 11, 30, 9);
      final metrics = aggregateHealthSessionMetrics(
        samples: const <HealthSyncSample>[],
        windowStart: start,
        windowEnd: start,
      );
      expect(metrics.hasMetrics, isFalse);
      expect(metrics.activeMinutes, isNull);
    });

    test('uses one-minute bucket thresholds when no workout overlaps', () {
      final start = DateTime(2026, 11, 30, 9);
      final samples = <HealthSyncSample>[
        HealthSyncSample(
          kind: HealthSyncMetricKind.steps,
          numericValue: 40,
          startTime: start.add(const Duration(seconds: 10)),
          endTime: start.add(const Duration(seconds: 40)),
          sourceName: 'Wear OS',
        ),
      ];
      final metrics = aggregateHealthSessionMetrics(
        samples: samples,
        windowStart: start,
        windowEnd: start.add(const Duration(minutes: 2)),
      );
      // 40 steps inside minute 1 activates that bucket; the second is empty.
      expect(metrics.activeMinutes, 1);
      expect(metrics.steps, 40);
    });
  });

  group('watch workout extraction', () {
    test('extracts unmatched watch runs and skips overlapping windows', () {
      final now = DateTime(2026, 11, 30, 14);
      final samples = <HealthSyncSample>[
        HealthSyncSample(
          kind: HealthSyncMetricKind.workout,
          numericValue: 0,
          startTime: now.subtract(const Duration(hours: 5)),
          endTime: now.subtract(const Duration(hours: 4, minutes: 30)),
          sourceName: 'Wear OS',
          uuid: 'existing-run',
          workoutActivityType: 'RUNNING',
          workoutCalories: 200,
        ),
        HealthSyncSample(
          kind: HealthSyncMetricKind.workout,
          numericValue: 0,
          startTime: now.subtract(const Duration(hours: 8)),
          endTime: now.subtract(const Duration(hours: 7, minutes: 35)),
          sourceName: 'Garmin Connect',
          uuid: 'garmin-run-1',
          workoutActivityType: 'RUNNING',
          workoutCalories: 260,
          workoutDistanceMeters: 4200,
        ),
      ];
      final runs = extractUnmatchedWatchRuns(
        samples: samples,
        existingRunWindows: [
          HealthTimeWindow(
            start: now.subtract(const Duration(hours: 5)),
            end: now.subtract(const Duration(hours: 4, minutes: 30)),
          ),
        ],
      );
      expect(runs, hasLength(1));
      expect(runs.single.id, 'hc_run_garmin-run-1');
      expect(runs.single.distanceMeters, 4200);
      expect(runs.single.calories, 260);
      expect(runs.single.usedGps, isTrue);
      expect(runs.single.locationLabel, 'Garmin Connect');
    });

    test('extracts unmatched non-running watch workouts idempotently', () {
      final now = DateTime(2026, 11, 30, 14);
      final samples = <HealthSyncSample>[
        HealthSyncSample(
          kind: HealthSyncMetricKind.workout,
          numericValue: 0,
          startTime: now.subtract(const Duration(hours: 10)),
          endTime: now.subtract(const Duration(hours: 9, minutes: 25)),
          sourceName: 'Garmin Connect',
          uuid: 'garmin-hiit-1',
          workoutActivityType: 'HIGH_INTENSITY_INTERVAL_TRAINING',
          workoutCalories: 310,
        ),
      ];
      final workouts = extractUnmatchedWatchWorkouts(
        samples: samples,
        existingSessionWindows: const [],
      );
      expect(workouts, hasLength(1));
      expect(workouts.single.id, 'hc_garmin-hiit-1');
      expect(workouts.single.activityTitle, 'HIIT');
      expect(workouts.single.metrics.activeCalories, 310);
      expect(
        extractUnmatchedWatchWorkouts(
          samples: samples,
          existingSessionWindows: [
            HealthTimeWindow(
              start: now.subtract(const Duration(hours: 10)),
              end: now.subtract(const Duration(hours: 9, minutes: 25)),
            ),
          ],
        ),
        isEmpty,
      );
    });
  });

  group('HealthSessionMetrics activity payloads', () {
    test(
      'projects active minutes, steps and distance onto record payloads',
      () {
        const metrics = HealthSessionMetrics(
          activeMinutes: 36,
          steps: 940,
          distanceMeters: 5000,
          activeCalories: 340,
        );
        expect(metrics.toActivityPayloads(), <Map<String, Object>>[
          <String, Object>{
            'activityType': 'exerciseTime',
            'value': 36,
            'unit': 'min',
          },
          <String, Object>{
            'activityType': 'steps',
            'value': 940,
            'unit': 'count',
          },
          <String, Object>{
            'activityType': 'distance',
            'value': 5000.0,
            'unit': 'm',
          },
        ]);
      },
    );

    test('round-trips JSON and exposes display calories', () {
      const metrics = HealthSessionMetrics(
        avgHeartRate: 120,
        heartRateSamples: [100, 120],
        totalCalories: 200,
        activeMinutes: 10,
        sourceName: 'Garmin Connect',
      );
      final restored = HealthSessionMetrics.fromJson(metrics.toJson());
      expect(restored.avgHeartRate, 120);
      expect(restored.heartRateSamples, [100, 120]);
      expect(restored.displayCalories, 200);
      expect(restored.sourceName, 'Garmin Connect');
    });
  });
}
