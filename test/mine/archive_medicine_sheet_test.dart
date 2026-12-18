import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/mine/domain/entities/dashboard.dart';
import 'package:luminous/features/mine/presentation/widgets/sections/archive/archive_row.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mocks/health_context.dart';
import '../helpers/test_forui_app.dart';

const _archivedMedicine = CurrentMedicineItem(
  id: 'med-archived-1',
  source: 'manual',
  sourceRefId: null,
  displayName: 'Amoxicillin',
  strengthText: '500mg',
  doseText: null,
  route: 'oral',
  startedAt: '2025-12-01',
  endedAt: '2026-01-01',
  isCurrent: false,
  note: null,
  createdAt: '',
  updatedAt: '',
);

void main() {
  testWidgets(
    'archive medicine sheet lists stopped medicines even with no active ones',
    (tester) async {
      final snapshot = testHealthSnapshot(
        archivedMedicines: const [_archivedMedicine],
      );
      final dashboard = MineDashboard.signedOut().copyWith(
        archiveEntries: const [
          MineArchiveEntry(
            titleKey: MineCopyKey.archiveMedicineTitle,
            subtitleKey: MineCopyKey.archiveMedicineSubtitle,
            route: '/mine/medicine/new',
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            healthContextSnapshotProvider.overrideWith((ref) async => snapshot),
          ],
          child: TestForuiApp(
            home: Scaffold(
              body: ArchiveRow(
                entry: dashboard.archiveEntries.single,
                dashboard: dashboard,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('当前用药'));
      await tester.pumpAndSettle();

      expect(find.text('Amoxicillin'), findsOneWidget);
      expect(find.text('已停用'), findsOneWidget);
      expect(find.text('停用日期 2026-01-01'), findsOneWidget);
    },
  );
}
