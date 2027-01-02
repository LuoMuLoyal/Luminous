import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_dependencies.dart';

PluginDirectoryItem _item(String id, {List<String> deps = const []}) {
  return PluginDirectoryItem(
    id: id,
    name: {'en-US': id},
    publisher: 'test',
    tier: PluginTier.official,
    kind: PluginKind.builtin,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/$id/',
    dependencies: PluginDependencyDeclaration(plugins: deps),
  );
}

void main() {
  test('transitive dependencies gate effective enablement', () {
    final entries = [
      PluginListEntry(directory: _item('a'), enabled: true),
      PluginListEntry(directory: _item('b', deps: ['a']), enabled: true),
      PluginListEntry(directory: _item('c', deps: ['b']), enabled: true),
    ];
    expect(resolvePluginDependencies(entries).map((entry) => entry.enabled), [
      true,
      true,
      true,
    ]);

    final withoutRoot = [
      PluginListEntry(directory: _item('a'), enabled: false),
      PluginListEntry(directory: _item('b', deps: ['a']), enabled: true),
      PluginListEntry(directory: _item('c', deps: ['b']), enabled: true),
    ];
    expect(
      resolvePluginDependencies(withoutRoot).map((entry) => entry.enabled),
      [false, false, false],
    );
  });

  test('missing dependencies and cycles disable dependents', () {
    final entries = [
      PluginListEntry(
        directory: _item('needs-missing', deps: ['nope']),
        enabled: true,
      ),
      PluginListEntry(
        directory: _item('cycle-a', deps: ['cycle-b']),
        enabled: true,
      ),
      PluginListEntry(
        directory: _item('cycle-b', deps: ['cycle-a']),
        enabled: true,
      ),
    ];
    expect(resolvePluginDependencies(entries).map((entry) => entry.enabled), [
      false,
      false,
      false,
    ]);
  });
}
