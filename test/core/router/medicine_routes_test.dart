import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/router/medicine/routes.dart';
import 'package:luminous/features/dose/presentation/routes.dart';
import 'package:luminous/features/medicine/presentation/routes.dart';
import 'package:luminous/features/reminder/presentation/routes.dart';

void main() {
  // Drift guard: core may not import feature code, so `MedicineRoutes` mirrors
  // the medicine feature's typed routes. Tests may cross layers; this keeps the
  // mirrored paths byte-identical to the typed route `location`.
  group('MedicineRoutes.detail mirrors MedicineDetailRoute', () {
    const cases = <({String source, String id})>[
      (source: 'cn', id: '123'),
      (source: 'drugbank', id: 'DB00945'),
      (source: '中文源', id: 'a b'),
      (source: 'x&y', id: 'p/q?r=1'),
    ];

    for (final c in cases) {
      test('source=${c.source} id=${c.id}', () {
        expect(
          MedicineRoutes.detail(source: c.source, id: c.id),
          MedicineDetailRoute(source: c.source, id: c.id).location,
        );
      });
    }
  });

  group('MedicineRoutes.reminder mirrors MedicineReminderDetailRoute', () {
    for (final id in <String>['med-001', '中文', 'a b', 'x&y=z?q=1']) {
      test('medicineId=$id', () {
        expect(
          MedicineRoutes.reminder(id),
          MedicineReminderDetailRoute(medicineId: id).location,
        );
      });
    }
  });

  group('MedicineRoutes.doseConfirm targets MedicineDoseConfirmRoute', () {
    test('encodes identifiers and action context safely', () {
      final location = MedicineRoutes.doseConfirm(
        reminderId: 'rem & 1',
        date: '2026-06-10',
        time: '21:30',
        currentMedicineId: 'med?1',
        notificationId: 42,
      );
      final uri = Uri.parse(location);
      expect(uri.path, const MedicineDoseConfirmRoute().location);
      expect(uri.queryParameters, <String, String>{
        'reminderId': 'rem & 1',
        'date': '2026-06-10',
        'time': '21:30',
        'currentMedicineId': 'med?1',
        'notificationId': '42',
      });
    });

    test('omits the optional notification id when absent', () {
      final location = MedicineRoutes.doseConfirm(
        reminderId: 'r',
        date: '2026-06-10',
        time: '21:30',
        currentMedicineId: 'med-1',
      );
      final uri = Uri.parse(location);
      expect(uri.path, const MedicineDoseConfirmRoute().location);
      expect(uri.queryParameters, <String, String>{
        'reminderId': 'r',
        'date': '2026-06-10',
        'time': '21:30',
        'currentMedicineId': 'med-1',
      });
    });
  });
}
