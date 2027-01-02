import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

void main() {
  test('health extensions are reusable across their target surfaces', () {
    final catalog = buildSurfaceCatalog();
    final review = catalog.ownedBy(SurfaceId.review);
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

    final medicineOwned = catalog.ownedBy(SurfaceId.medicine);
    for (final id in const [
      drugBlisterStripId,
      doseTaperTimelineId,
      doseHistoryCalendarId,
    ]) {
      expect(medicineOwned, contains(id), reason: 'medicine 应可挂载 ${id.value}');
    }

    expect(catalog.ownedBy(SurfaceId.today), contains(drugBlisterStripId));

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
    for (final surface in const [
      SurfaceId.record,
      SurfaceId.review,
      SurfaceId.medicine,
      SurfaceId.today,
    ]) {
      final defaults = catalog
          .defaultLayoutOf(surface)
          .placements
          .map((placement) => placement.id)
          .toSet();
      for (final id in extensions) {
        expect(
          defaults,
          isNot(contains(id)),
          reason: '${surface.wireValue} 默认布局不应包含 ${id.value}',
        );
      }
    }
  });
}
