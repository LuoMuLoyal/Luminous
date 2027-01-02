import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/utils/plugin_layout_sync.dart';
import 'package:luminous/shared/domain/composition/layout.dart';
import 'package:luminous/shared/domain/composition/size.dart';
import 'package:luminous/shared/domain/composition/surface.dart';
import 'package:luminous/shared/domain/failure.dart';

class _FakeLayoutRepository implements LayoutRepository {
  final List<(SurfaceId, SurfaceLayout)> writes = [];

  @override
  TaskEither<LucentFailure, Map<SurfaceId, SurfaceLayout>> readAll() {
    return TaskEither.right(const {});
  }

  @override
  TaskEither<LucentFailure, SurfaceLayout> write(
    SurfaceId surface,
    SurfaceLayout layout, {
    int? ifVersion,
  }) {
    writes.add((surface, layout));
    return TaskEither.right(layout);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PluginDirectoryItem> plugin(String id) async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    return items.firstWhere((item) => item.id == id);
  }

  test('enable applies contributed SurfaceLayout from assets', () async {
    final layouts = _FakeLayoutRepository();
    await syncPluginLayoutContributions(
      directory: await plugin(OfficialPluginIds.todayFocusLayout),
      enabled: true,
      layouts: layouts,
    );
    expect(layouts.writes, hasLength(1));
    expect(layouts.writes.single.$1, SurfaceId.today);
    expect(layouts.writes.single.$2.placements, isNotEmpty);
    expect(
      layouts.writes.single.$2.placements.any(
        (placement) => placement.id.value == 'daily.greeting',
      ),
      isTrue,
    );
  });

  test(
    'core default layout templates are not applied as user layouts',
    () async {
      final layouts = _FakeLayoutRepository();
      await syncPluginLayoutContributions(
        directory: await plugin(OfficialPluginIds.todayCore),
        enabled: true,
        layouts: layouts,
      );
      expect(layouts.writes, isEmpty);
    },
  );

  test('disable does not rewrite layout', () async {
    final layouts = _FakeLayoutRepository();
    await syncPluginLayoutContributions(
      directory: await plugin(OfficialPluginIds.todayFocusLayout),
      enabled: false,
      layouts: layouts,
    );
    expect(layouts.writes, isEmpty);
  });

  test('record quick layout enables the quick-capture template', () async {
    final recordDirectory = await plugin(OfficialPluginIds.recordQuickLayout);
    final layouts = _FakeLayoutRepository();

    await syncPluginLayoutContributions(
      directory: recordDirectory,
      enabled: true,
      layouts: layouts,
    );

    expect(layouts.writes, hasLength(1));
    expect(layouts.writes.single.$1, SurfaceId.record);
    expect(
      layouts.writes.single.$2.placements.map((p) => p.id.value).toList(),
      <String>['calendar.strip', 'quick_entry.daily', 'timeline.daily'],
    );
    expect(
      layouts.writes.single.$2.placements.first.size,
      ComponentSize.compact,
    );

    layouts.writes.clear();
    await syncPluginLayoutContributions(
      directory: recordDirectory,
      enabled: false,
      layouts: layouts,
    );
    expect(layouts.writes, isEmpty);
  });
}
