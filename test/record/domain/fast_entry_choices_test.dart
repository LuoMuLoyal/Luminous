import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/utils/fast_entry_choices.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('zh'));
  });

  group('RecordFastChoice', () {
    test('can be constructed with required label only', () {
      const choice = RecordFastChoice(label: 'Test');
      expect(choice.label, 'Test');
      expect(choice.prefix, isNull);
      expect(choice.title, isNull);
      expect(choice.value, isNull);
      expect(choice.unit, isNull);
      expect(choice.note, isNull);
      expect(choice.payload, isNull);
    });

    test('can be constructed with all fields', () {
      const choice = RecordFastChoice(
        label: 'Test',
        prefix: SizedBox(),
        title: 'Title',
        value: '100',
        unit: 'ml',
        note: 'A note',
        payload: {'key': 'value'},
      );
      expect(choice.label, 'Test');
      expect(choice.title, 'Title');
      expect(choice.value, '100');
      expect(choice.unit, 'ml');
      expect(choice.note, 'A note');
      expect(choice.payload, {'key': 'value'});
    });
  });

  group('recordFastEntryChoicesFor', () {
    group('DailyRecordKind.water', () {
      test('returns 4 choices', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.water, l10n);
        expect(choices, hasLength(4));
      });

      test('choices have correct values and units', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.water, l10n);
        expect(choices[0].value, '250');
        expect(choices[0].unit, l10n.recordWaterUnitMl);
        expect(choices[1].value, '500');
        expect(choices[1].unit, l10n.recordWaterUnitMl);
        expect(choices[2].value, '1');
        expect(choices[2].unit, l10n.recordWaterUnitCup);
        expect(choices[3].value, '1');
        expect(choices[3].unit, l10n.recordWaterUnitTimes);
      });

      test('labels match l10n strings', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.water, l10n);
        expect(choices[0].label, l10n.recordFastChoiceWater250ml);
        expect(choices[1].label, l10n.recordFastChoiceWater500ml);
        expect(choices[2].label, l10n.recordFastChoiceWater1Cup);
        expect(choices[3].label, l10n.recordFastChoiceWater1Time);
      });
    });

    group('DailyRecordKind.symptom', () {
      test('returns every catalog symptom choice', () {
        final choices = recordFastEntryChoicesFor(
          DailyRecordKind.symptom,
          l10n,
        );
        expect(choices, hasLength(9));
      });

      test('labels match l10n strings', () {
        final choices = recordFastEntryChoicesFor(
          DailyRecordKind.symptom,
          l10n,
        );
        expect(choices[0].label, l10n.recordFastChoiceSymptomHeadache);
        expect(choices[1].label, l10n.recordFastChoiceSymptomStomachache);
        expect(choices[2].label, l10n.recordFastChoiceSymptomDizzy);
        expect(choices[3].label, l10n.recordFastChoiceSymptomFever);
      });

      test('choices carry symptom catalog codes', () {
        final choices = recordFastEntryChoicesFor(
          DailyRecordKind.symptom,
          l10n,
        );
        expect(choices.map(recordFastChoiceCode), [
          'headache',
          'stomachache',
          'dizzy',
          'fever',
          'nausea',
          'cough',
          'fatigue',
          'insomnia',
          'other',
        ]);
        // 严重度由调用方按设置补进 payload；基础列表不带展示值。
        for (final choice in choices) {
          expect(choice.value, isNull);
        }
      });
    });

    group('DailyRecordKind.note', () {
      test('returns 4 note choices', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.note, l10n);
        expect(choices, hasLength(4));
      });

      test('note field matches label', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.note, l10n);
        for (final c in choices) {
          expect(c.note, c.label);
        }
      });

      test('labels match l10n strings', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.note, l10n);
        expect(choices[0].label, l10n.recordFastChoiceNoteStable);
        expect(choices[1].label, l10n.recordFastChoiceNoteTired);
        expect(choices[2].label, l10n.recordFastChoiceNoteBusy);
        expect(choices[3].label, l10n.recordFastChoiceNoteRecovered);
      });
    });

    group('DailyRecordKind.mood', () {
      test('returns 5 mood choices', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.mood, l10n);
        expect(choices, hasLength(5));
      });

      test('labels match l10n strings', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.mood, l10n);
        expect(choices[0].label, l10n.recordFastChoiceMoodGreat);
        expect(choices[1].label, l10n.recordFastChoiceMoodGood);
        expect(choices[2].label, l10n.recordFastChoiceMoodOkay);
        expect(choices[3].label, l10n.recordFastChoiceMoodBad);
        expect(choices[4].label, l10n.recordFastChoiceMoodTerrible);
      });

      test('payload contains moodLevel from 5 down to 1', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.mood, l10n);
        expect(choices[0].payload?['moodLevel'], 5);
        expect(choices[1].payload?['moodLevel'], 4);
        expect(choices[2].payload?['moodLevel'], 3);
        expect(choices[3].payload?['moodLevel'], 2);
        expect(choices[4].payload?['moodLevel'], 1);
      });

      test('payload contains moodLabel string', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.mood, l10n);
        expect(choices[0].payload?['moodLabel'], 'great');
        expect(choices[1].payload?['moodLabel'], 'good');
        expect(choices[2].payload?['moodLabel'], 'okay');
        expect(choices[3].payload?['moodLabel'], 'bad');
        expect(choices[4].payload?['moodLabel'], 'terrible');
      });

      test('prefix is a Text widget (emoji)', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.mood, l10n);
        for (final c in choices) {
          expect(c.prefix, isA<Text>());
        }
      });
    });

    group('mood payload helpers', () {
      test('builds canonical payload for a selected level', () {
        expect(moodPayloadForLevel(5), {'moodLevel': 5, 'moodLabel': 'great'});
        expect(moodPayloadForLevel(3), {'moodLevel': 3, 'moodLabel': 'okay'});
        expect(moodPayloadForLevel(1), {
          'moodLevel': 1,
          'moodLabel': 'terrible',
        });
        expect(moodPayloadForLevel(null), isNull);
        expect(moodPayloadForLevel(0), isNull);
        expect(moodPayloadForLevel(6), isNull);
      });

      test(
        'restores level from structured payload or legacy numeric value',
        () {
          expect(
            moodLevelFromStored(
              payload: const {'moodLevel': 4, 'moodLabel': 'good'},
            ),
            4,
          );
          expect(
            moodLevelFromStored(payload: const {'moodLabel': 'terrible'}),
            1,
          );
          expect(moodLevelFromStored(payload: const {}, value: '5'), 5);
          expect(moodLevelFromStored(payload: null, value: '9'), isNull);
          expect(
            moodLevelFromStored(payload: const {'moodLabel': 'unknown_mood'}),
            isNull,
          );
        },
      );
    });

    group('unmapped kinds return empty list', () {
      // 餐食不再有硬编码快录选项：走相机 / 手动确认弹窗。
      test('meal returns empty', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.meal, l10n);
        expect(choices, isEmpty);
      });

      test('vital returns empty', () {
        final choices = recordFastEntryChoicesFor(DailyRecordKind.vital, l10n);
        expect(choices, isEmpty);
      });

      test('activity returns empty', () {
        final choices = recordFastEntryChoicesFor(
          DailyRecordKind.activity,
          l10n,
        );
        expect(choices, isEmpty);
      });
    });
  });
}
