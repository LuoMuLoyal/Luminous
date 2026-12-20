import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/medicine/domain/services/reminder_notification_payload.dart';

void main() {
  group('ReminderNotificationPayload.encode', () {
    test(
      'produces a JSON string with action, reminder and medicine identifiers',
      () {
        const payload = ReminderNotificationPayload(
          reminderId: 'reminder-1',
          date: '2026-06-10',
          time: '21:30',
          currentMedicineId: 'med-1',
        );

        expect(
          payload.encode(),
          '{"action":"medicine_reminder","reminderId":"reminder-1","date":"2026-06-10","time":"21:30","currentMedicineId":"med-1"}',
        );
      },
    );
  });

  group('ReminderNotificationPayload.tryParse', () {
    test('round-trips an encoded payload', () {
      const payload = ReminderNotificationPayload(
        reminderId: 'reminder-1',
        date: '2026-06-10',
        time: '21:30',
        currentMedicineId: 'med-1',
      );

      final parsed = ReminderNotificationPayload.tryParse(payload.encode());

      expect(parsed, isNotNull);
      expect(parsed!.reminderId, 'reminder-1');
      expect(parsed.date, '2026-06-10');
      expect(parsed.time, '21:30');
      expect(parsed.currentMedicineId, 'med-1');
    });

    test('rejects missing action, wrong action, and missing medicine', () {
      expect(
        ReminderNotificationPayload.tryParse(
          '{"reminderId":"r","date":"2026-06-10","time":"21:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"ai_today_summary","reminderId":"r","date":"2026-06-10","time":"21:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"21:30"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"21:30","currentMedicineId":"  "}',
        ),
        isNull,
      );
    });

    test('returns null for null or empty input', () {
      expect(ReminderNotificationPayload.tryParse(null), isNull);
      expect(ReminderNotificationPayload.tryParse(''), isNull);
      expect(ReminderNotificationPayload.tryParse('   '), isNull);
    });

    test('returns null for malformed JSON', () {
      expect(ReminderNotificationPayload.tryParse('not json'), isNull);
      expect(ReminderNotificationPayload.tryParse('{"reminderId":'), isNull);
    });

    test('returns null for non-map JSON', () {
      expect(ReminderNotificationPayload.tryParse('[1, 2, 3]'), isNull);
      expect(ReminderNotificationPayload.tryParse('"plain string"'), isNull);
      expect(ReminderNotificationPayload.tryParse('42'), isNull);
    });

    test('returns null when a required field is missing', () {
      expect(
        ReminderNotificationPayload.tryParse('{"date":"2026-06-10"}'),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"reminderId":"r","time":"21:30"}',
        ),
        isNull,
      );
    });

    test('returns null when fields have non-string types', () {
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":123,"date":"2026-06-10","time":"21:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":null,"time":"21:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
    });

    test('returns null for non-conforming date or time values', () {
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026/06/10","time":"21:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"9:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"21:30:00","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
    });

    test('returns null for out-of-range times', () {
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"24:00","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"25:30","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"21:60","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"21:5","currentMedicineId":"med-1"}',
        ),
        isNull,
      );
    });

    test('accepts boundary times', () {
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"00:00","currentMedicineId":"med-1"}',
        ),
        isNotNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"23:59","currentMedicineId":"med-1"}',
        ),
        isNotNull,
      );
      expect(
        ReminderNotificationPayload.tryParse(
          '{"action":"medicine_reminder","reminderId":"r","date":"2026-06-10","time":"09:05","currentMedicineId":"med-1"}',
        ),
        isNotNull,
      );
    });
  });
}
