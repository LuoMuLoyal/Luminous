import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/health_data/domain/sleep/sleep_stages_analysis.dart';

final _base = DateTime.utc(2026, 1, 1, 23);

List<SleepStageInterval> _stages(List<(String, int)> blocks) {
  final result = <SleepStageInterval>[];
  var current = _base;
  for (final (stage, minutes) in blocks) {
    final end = current.add(Duration(minutes: minutes));
    result.add(
      SleepStageInterval(
        stage: parseSleepStageType(stage),
        startTime: current,
        endTime: end,
      ),
    );
    current = end;
  }
  return result;
}

List<SleepStageInterval> _hypnogram(List<SleepStageType> stages) {
  return [
    for (var i = 0; i < stages.length; i++)
      SleepStageInterval(
        stage: stages[i],
        startTime: _base.add(Duration(minutes: 30 * i)),
        endTime: _base.add(Duration(minutes: 30 * (i + 1))),
      ),
  ];
}

void main() {
  group('measuredSleepStages', () {
    test('reports phase and awake measurement like the upstream table', () {
      final cases = <(List<SleepStageType>, ({bool hasPhases, bool awake}))>[
        (const [], (hasPhases: false, awake: false)),
        (const [SleepStageType.inBed], (hasPhases: false, awake: false)),
        (
          const [SleepStageType.sleeping, SleepStageType.unknown],
          (hasPhases: false, awake: false),
        ),
        (
          const [SleepStageType.sleeping, SleepStageType.awake],
          (hasPhases: false, awake: true),
        ),
        (const [SleepStageType.awake], (hasPhases: false, awake: true)),
        (
          const [SleepStageType.light, SleepStageType.deep],
          (hasPhases: true, awake: true),
        ),
        (
          const [SleepStageType.sleeping, SleepStageType.rem],
          (hasPhases: true, awake: true),
        ),
      ];
      for (final (stages, expected) in cases) {
        final result = measuredSleepStages(_hypnogram(stages));
        expect(result, (
          hasPhases: expected.hasPhases,
          measuredAwake: expected.awake,
        ));
      }
    });
  });

  group('sleepAwakenings', () {
    test('no stages -> null', () {
      expect(sleepAwakenings(const []), isNull);
    });

    test('none without a sleep stage', () {
      expect(sleepAwakenings(_stages([('in_bed', 10), ('awake', 30)])), isNull);
    });

    test('awake before falling asleep and after final wake-up is ignored', () {
      final stages = _stages([
        ('awake', 15),
        ('light', 60),
        ('awake', 10),
        ('deep', 60),
        ('awake', 20),
      ]);
      expect(sleepAwakenings(stages), [10.0]);
    });

    test('touching awake blocks are one awakening', () {
      final stages = _stages([
        ('light', 60),
        ('awake', 8),
        ('awake', 7),
        ('awake', 14),
        ('deep', 60),
      ]);
      expect(sleepAwakenings(stages), [29.0]);
    });

    test('awake blocks stay apart across a gap', () {
      final all = _stages([
        ('light', 60),
        ('awake', 4),
        ('light', 2),
        ('awake', 4),
        ('deep', 60),
      ]);
      final light = all[0];
      final first = all[1];
      final second = all[3];
      final deep = all[4];
      expect(sleepAwakenings([light, first, second, deep]), [4.0, 4.0]);
    });

    test('in_bed and unknown do not open or close the sleep period', () {
      final stages = _stages([
        ('in_bed', 10),
        ('awake', 20),
        ('light', 60),
        ('awake', 10),
        ('deep', 60),
        ('unknown', 10),
        ('awake', 5),
      ]);
      expect(sleepAwakenings(stages), [10.0]);
    });

    test('orders stages by time', () {
      final fellAsleep = _stages([('awake', 15)]).single;
      final light = _stages([('awake', 15), ('light', 60)]).last;
      final awakening = _stages([
        ('awake', 15),
        ('light', 60),
        ('awake', 10),
      ]).last;
      final deep = _stages([
        ('awake', 15),
        ('light', 60),
        ('awake', 10),
        ('deep', 60),
      ]).last;
      final wokeUp = _stages([
        ('awake', 15),
        ('light', 60),
        ('awake', 10),
        ('deep', 60),
        ('awake', 20),
      ]).last;
      expect(sleepAwakenings([light, fellAsleep, wokeUp, deep, awakening]), [
        10.0,
      ]);
    });

    test('overlapping awake blocks are one awakening', () {
      final light = SleepStageInterval(
        stage: SleepStageType.light,
        startTime: _base,
        endTime: _base.add(const Duration(minutes: 60)),
      );
      final firstAwake = SleepStageInterval(
        stage: SleepStageType.awake,
        startTime: _base.add(const Duration(minutes: 60)),
        endTime: _base.add(const Duration(minutes: 70)),
      );
      final secondAwake = SleepStageInterval(
        stage: SleepStageType.awake,
        startTime: _base.add(const Duration(minutes: 65)),
        endTime: _base.add(const Duration(minutes: 72)),
      );
      final deep = SleepStageInterval(
        stage: SleepStageType.deep,
        startTime: _base.add(const Duration(minutes: 72)),
        endTime: _base.add(const Duration(minutes: 132)),
      );
      expect(sleepAwakenings([light, firstAwake, secondAwake, deep]), [12.0]);
    });

    for (final stage in ['in_bed', 'unknown']) {
      test('$stage blocks do not clip stages inside them', () {
        final night = _stages([('light', 60), ('awake', 10), ('deep', 60)]);
        final wholeNight = _stages([(stage, 130)]).single;
        expect(sleepAwakenings([wholeNight, ...night]), [10.0]);
      });
    }

    test(
      'a sleep stage inside an earlier awake block does not extend sleep',
      () {
        final prefix = _stages([('light', 60), ('awake', 10)]);
        final inside = _stages([('light', 62), ('deep', 1)]).last;
        expect(sleepAwakenings([...prefix, inside]), <double>[]);
      },
    );
  });

  group('significantAwakenings', () {
    test('counts awakenings longer than the threshold', () {
      expect(significantAwakenings([3.0, 5.0, 5.5, 29.0]), 2);
    });
  });
}
