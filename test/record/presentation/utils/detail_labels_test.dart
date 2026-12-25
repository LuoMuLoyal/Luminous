import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/labels/copy.dart';
import 'package:luminous/features/record/presentation/utils/detail_labels.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

DailyRecordItem _record({
  required DailyRecordKind kind,
  String? title,
  Map<String, dynamic>? payload,
}) {
  return DailyRecordItem(
    id: 'r1',
    kind: kind,
    occurredAt: '2026-07-12',
    title: title,
    payload: payload,
    attachments: const <DailyRecordAttachment>[],
    createdAt: '2026-07-12T08:00:00.000Z',
    updatedAt: '2026-07-12T08:00:00.000Z',
  );
}

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('metricTitleKeyFor', () {
    test('resolves vital metric payload keys', () {
      final cases = <(String, RecordCopyKey)>[
        ('heartRate', RecordCopyKey.metricHeartRate),
        ('bloodPressure', RecordCopyKey.metricBloodPressure),
        ('bloodOxygen', RecordCopyKey.metricBloodOxygen),
        ('bloodGlucose', RecordCopyKey.metricBloodGlucose),
        ('bodyTemperature', RecordCopyKey.metricBodyTemperature),
        ('weight', RecordCopyKey.metricWeight),
        ('respiratoryRate', RecordCopyKey.metricRespiratoryRate),
        ('height', RecordCopyKey.metricHeight),
      ];
      for (final (vitalType, expectedKey) in cases) {
        final record = _record(
          kind: DailyRecordKind.vital,
          payload: {'vitalType': vitalType},
        );
        expect(metricTitleKeyFor(record), expectedKey, reason: vitalType);
      }
    });

    test('resolves activity metric payload keys', () {
      final cases = <(String, RecordCopyKey)>[
        ('steps', RecordCopyKey.metricSteps),
        ('flightsClimbed', RecordCopyKey.metricFlightsClimbed),
        ('exerciseTime', RecordCopyKey.metricExerciseTime),
      ];
      for (final (activityType, expectedKey) in cases) {
        final record = _record(
          kind: DailyRecordKind.activity,
          payload: {'activityType': activityType},
        );
        expect(metricTitleKeyFor(record), expectedKey, reason: activityType);
      }
    });

    test('resolves water metric from metricType payload', () {
      final record = _record(
        kind: DailyRecordKind.water,
        payload: {'metricType': 'water', 'externalId': 'ext-1'},
      );
      expect(metricTitleKeyFor(record), RecordCopyKey.metricWater);
    });

    test('returns null for non-metric records and unknown payload keys', () {
      expect(metricTitleKeyFor(_record(kind: DailyRecordKind.water)), isNull);
      expect(
        metricTitleKeyFor(
          _record(
            kind: DailyRecordKind.water,
            payload: {'externalId': 'legacy-water'},
          ),
        ),
        isNull,
      );
      expect(
        metricTitleKeyFor(
          _record(
            kind: DailyRecordKind.vital,
            payload: {'vitalType': 'unknown'},
          ),
        ),
        isNull,
      );
      expect(
        metricTitleKeyFor(
          _record(kind: DailyRecordKind.meal, payload: {'dishes': []}),
        ),
        isNull,
      );
    });
  });

  group('metricTitle / recordCopy', () {
    test('renders localized title for each metric key', () {
      final record = _record(
        kind: DailyRecordKind.vital,
        payload: {'vitalType': 'heartRate'},
      );
      expect(metricTitle(zh, record), '心率');
      expect(metricTitle(en, record), 'Heart Rate');
      expect(
        recordCopy(en, RecordCopyKey.metricBloodPressure),
        'Blood Pressure',
      );
      expect(recordCopy(zh, RecordCopyKey.metricBloodOxygen), '血氧');
      expect(
        recordCopy(en, RecordCopyKey.metricFlightsClimbed),
        'Flights Climbed',
      );
      expect(recordCopy(zh, RecordCopyKey.metricWater), '饮水量');
      expect(recordCopy(en, RecordCopyKey.metricHeight), 'Height');
    });

    test('bounds all metric copy keys to non-empty localized strings', () {
      const keys = <RecordCopyKey>[
        RecordCopyKey.metricHeartRate,
        RecordCopyKey.metricBloodPressure,
        RecordCopyKey.metricBloodOxygen,
        RecordCopyKey.metricBloodGlucose,
        RecordCopyKey.metricBodyTemperature,
        RecordCopyKey.metricWeight,
        RecordCopyKey.metricRespiratoryRate,
        RecordCopyKey.metricSteps,
        RecordCopyKey.metricFlightsClimbed,
        RecordCopyKey.metricExerciseTime,
        RecordCopyKey.metricHeight,
        RecordCopyKey.metricWater,
      ];
      for (final key in keys) {
        expect(recordCopy(zh, key), isNotEmpty, reason: key.name);
        expect(recordCopy(en, key), isNotEmpty, reason: key.name);
      }
    });
  });

  group('recordDisplayTitle', () {
    test('localizes legacy rows with persisted Chinese metric titles', () {
      final legacy = _record(
        kind: DailyRecordKind.vital,
        title: '心率',
        payload: {'vitalType': 'heartRate'},
      );
      expect(recordDisplayTitle(zh, legacy), '心率');
      expect(recordDisplayTitle(en, legacy), 'Heart Rate');
    });

    test('prefers localized metric name over stored title', () {
      final record = _record(
        kind: DailyRecordKind.activity,
        title: '步数',
        payload: {'activityType': 'steps'},
      );
      expect(recordDisplayTitle(en, record), 'Steps');
    });

    test('keeps custom manual titles and falls back to kind label', () {
      final custom = _record(
        kind: DailyRecordKind.water,
        title: 'Morning Water',
      );
      expect(recordDisplayTitle(en, custom), 'Morning Water');

      final untitled = _record(kind: DailyRecordKind.water);
      expect(recordDisplayTitle(zh, untitled), '饮水');
      expect(recordDisplayTitle(en, untitled), 'Water');
    });
  });

  group('editableRecordTitle', () {
    test('does not seed legacy metric titles into the edit form', () {
      final legacy = _record(
        kind: DailyRecordKind.vital,
        title: '心率',
        payload: {'vitalType': 'heartRate'},
      );
      expect(editableRecordTitle(legacy), '');
    });

    test('preserves titles for non-metric records', () {
      final custom = _record(
        kind: DailyRecordKind.water,
        title: 'Morning Water',
      );
      expect(editableRecordTitle(custom), 'Morning Water');
    });
  });
}
