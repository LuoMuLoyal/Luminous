import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/medicine/presentation/components/catalog.dart'
    as medicine;
import 'package:luminous/features/record/presentation/components/catalog.dart';
import 'package:luminous/features/review/presentation/components/catalog.dart';
import 'package:luminous/features/today/presentation/components/catalog.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

void main() {
  test('health extensions are reusable across their target surfaces', () {
    final review = reviewSurfaceDefinition.owned;
    for (final id in const [
      labTrendBandId,
      labResultRowsId,
      labDocumentRowId,
      timelineDocumentsId,
      labBiomarkerCardId,
      labComparisonTableId,
      vitalsTrendChartId,
      doseHistoryCalendarId,
    ]) {
      expect(review, contains(id), reason: 'review 应可挂载 ${id.value}');
    }

    final medicineOwned = medicine.medicineSurfaceDefinition.owned;
    for (final id in const [
      drugBlisterStripId,
      doseTaperTimelineId,
      doseHistoryCalendarId,
    ]) {
      expect(medicineOwned, contains(id), reason: 'medicine 应可挂载 ${id.value}');
    }

    expect(todaySurfaceDefinition.owned, contains(drugBlisterStripId));

    // Opt-in only: none of the new extensions may alter the default layouts.
    const extensions = <ComponentId>[
      labTrendBandId,
      labResultRowsId,
      labDocumentRowId,
      timelineDocumentsId,
      labBiomarkerCardId,
      labComparisonTableId,
      vitalsTrendChartId,
      drugBlisterStripId,
      doseTaperTimelineId,
      doseHistoryCalendarId,
      cycleCalendarId,
      cycleSymptomChipsId,
      cycleFlowPickerId,
    ];
    for (final definition in const [
      recordSurfaceDefinition,
      reviewSurfaceDefinition,
      medicine.medicineSurfaceDefinition,
      todaySurfaceDefinition,
    ]) {
      final defaults = definition.defaultLayout.placements
          .map((placement) => placement.id)
          .toSet();
      for (final id in extensions) {
        expect(
          defaults,
          isNot(contains(id)),
          reason: '${definition.surface.wireValue} 默认布局不应包含 ${id.value}',
        );
      }
    }
  });
}
