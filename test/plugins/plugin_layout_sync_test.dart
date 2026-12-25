import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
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

  const directory = PluginDirectoryItem(
    id: OfficialPluginIds.todayFocusLayout,
    name: {'en-US': 'Today focus layout'},
    description: null,
    publisher: 'luminous',
    tier: PluginTier.official,
    kind: PluginKind.declarative,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/luminous.today-focus-layout/',
    permissions: [],
    removable: true,
    safetyCritical: false,
    defaultEnabled: false,
  );

  test('enable applies contributed SurfaceLayout from assets', () async {
    final layouts = _FakeLayoutRepository();
    await syncPluginLayoutContributions(
      directory: directory,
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

  test('disable does not rewrite layout', () async {
    final layouts = _FakeLayoutRepository();
    await syncPluginLayoutContributions(
      directory: directory,
      enabled: false,
      layouts: layouts,
    );
    expect(layouts.writes, isEmpty);
  });

  test('record quick layout enables the quick-capture template', () async {
    const recordDirectory = PluginDirectoryItem(
      id: OfficialPluginIds.recordQuickLayout,
      name: {'en-US': 'Record quick-capture layout'},
      description: null,
      publisher: 'luminous',
      tier: PluginTier.official,
      kind: PluginKind.declarative,
      version: '1.0.0',
      minAppVersion: '0.1.0',
      pluginApi: '^1',
      path: 'plugins/luminous.record-quick-layout/',
      permissions: [
        PluginPermission(
          scope: 'layout.write',
          reason: 'Apply the quick-capture Record layout',
          resources: ['record'],
        ),
      ],
      removable: true,
      safetyCritical: false,
      defaultEnabled: false,
    );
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
