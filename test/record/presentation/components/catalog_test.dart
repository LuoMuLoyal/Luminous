import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/cycle/presentation/components/catalog.dart';
import 'package:luminous/features/habit/presentation/components/catalog.dart';
import 'package:luminous/features/health_data/presentation/components/catalog.dart';
import 'package:luminous/features/labs/presentation/components/catalog.dart';
import 'package:luminous/features/meds/presentation/components/catalog.dart';
import 'package:luminous/features/plan/presentation/components/catalog.dart';
import 'package:luminous/features/record/presentation/components/catalog.dart';
import 'package:luminous/features/workout/presentation/components/catalog.dart';

/// record 表面的组件目录契约。
List<Override> _recordOnlyOverrides(SurfaceDefinition record) => [
  componentRegistryProvider.overrideWithValue(_recordRegistry()),
  surfaceCatalogProvider.overrideWithValue(SurfaceCatalog([record])),
];

ComponentRegistry _recordRegistry() {
  final registry = ComponentRegistry();
  registerRecordComponents(registry);
  registerHabitComponents(registry);
  registerHealthDataComponents(registry);
  registerLabsComponents(registry);
  registerCycleComponents(registry);
  registerPlanComponents(registry);
  registerMedsComponents(registry);
  registerWorkoutComponents(registry);
  return registry;
}

void main() {
  final record = buildSurfaceCatalog().definitionOf(SurfaceId.record)!;

  test('registers every record component by a domain.view id', () {
    final registry = _recordRegistry();
    for (final placement in record.defaultLayout.placements) {
      expect(
        registry.contains(placement.id),
        isTrue,
        reason: '${placement.id} 出现在默认布局里却没有注册',
      );
    }
    expect(registry.length, record.owned.length);
  });

  test('component ids never name the record tab', () {
    for (final id in record.owned) {
      expect(
        id.value.split('.').first,
        isNot(anyOf('record', 'tab')),
        reason: '${id.value} 的首段不应该是一个 tab 名',
      );
    }
  });

  test('default layout only uses owned components', () {
    final defaultIds = record.defaultLayout.placements
        .map((placement) => placement.id)
        .toList();
    expect(record.owned, containsAll(defaultIds));
    expect(defaultIds.toSet().length, defaultIds.length, reason: '默认布局有重复组件');
  });

  test('registering into a shared registry throws on a duplicate id', () {
    final registry = _recordRegistry();
    expect(
      () => registerRecordComponents(registry),
      throwsA(isA<StateError>()),
    );
  });

  group('surface overrides', () {
    testWidgets('surface catalog resolves record default layout', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: _recordOnlyOverrides(record),
      );
      addTearDown(container.dispose);

      final catalog = container.read(surfaceCatalogProvider);
      expect(catalog.definitionOf(SurfaceId.record), isNotNull);
      expect(catalog.ownedBy(SurfaceId.record), record.owned);
    });
  });
}
