import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plugins/data/bundled_catalog.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generated bundled catalog matches the plugins assets', () async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    expect(
      BundledPluginCatalog.items.map((item) => item.id).toList(),
      items.map((item) => item.id).toList(),
    );
    for (var i = 0; i < items.length; i++) {
      final bundled = BundledPluginCatalog.items[i];
      final local = items[i];
      expect(bundled.contributions, local.contributions, reason: local.id);
      expect(bundled.defaultEnabled, local.defaultEnabled, reason: local.id);
      expect(bundled.permissions, local.permissions, reason: local.id);
    }
  });

  test('default layouts come from enabled plugin layout templates', () {
    final catalog = buildSurfaceCatalog();
    for (final surface in const [
      SurfaceId.today,
      SurfaceId.record,
      SurfaceId.medicine,
      SurfaceId.review,
      SurfaceId.mine,
    ]) {
      final layout = catalog.defaultLayoutOf(surface);
      expect(layout.placements, isNotEmpty, reason: surface.wireValue);
      for (final placement in layout.placements) {
        expect(
          catalog.ownedBy(surface),
          contains(placement.id),
          reason: '${surface.wireValue} 默认布局引用了未归属该表面的组件',
        );
      }
    }
  });
}
