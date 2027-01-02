import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/mine/presentation/components/catalog.dart';

/// Guards the `mine` component catalog in isolation.
void main() {
  test('registers every component of the surface definition', () {
    final registry = ComponentRegistry();
    registerMineComponents(registry);
    final mine = buildSurfaceCatalog().definitionOf(SurfaceId.mine)!;

    final mounted = mine.defaultLayout.placements
        .map((placement) => placement.id)
        .toList();

    expect(mounted, isNotEmpty);
    for (final id in mounted) {
      expect(registry.contains(id), isTrue, reason: 'not registered: $id');
      expect(
        mine.owned,
        contains(id),
        reason: 'default layout mounts an id the surface cannot host: $id',
      );
    }
    expect(registry.length, mine.owned.length);
  });

  test('component ids are <domain>.<view> and never mention the tab', () {
    final registry = ComponentRegistry();
    registerMineComponents(registry);

    for (final component in registry.components) {
      expect(component.id.isValid, isTrue, reason: component.id.value);
      expect(
        component.id.value.split('.').first,
        isNot('mine'),
        reason: 'ids name what they show, not the surface hosting them',
      );
    }
  });

  test('surface is mine and mounts every default placement', () {
    final mine = buildSurfaceCatalog().definitionOf(SurfaceId.mine)!;
    expect(mine.surface, SurfaceId.mine);
    expect(mine.defaultLayout.placements.length, mine.owned.length);
  });

  test('surface catalog exposes the mine surface', () {
    final mine = buildSurfaceCatalog().definitionOf(SurfaceId.mine)!;
    final catalog = SurfaceCatalog([mine]);
    expect(
      catalog.defaultLayoutOf(SurfaceId.mine).placements.length,
      mine.owned.length,
    );
    expect(catalog.ownedBy(SurfaceId.mine), isNotEmpty);
  });
}
