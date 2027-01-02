import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_local_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';

/// Every composable component is claimed by exactly one official builtin
/// plugin manifest. No core component may bypass plugin ownership.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every registered component is owned by exactly one plugin', () async {
    final items = await PluginsLocalCatalog().loadCompatible(
      appVersion: '0.1.0',
    );
    final owners = <String, List<String>>{};
    for (final item in items) {
      final manifest =
          jsonDecode(await rootBundle.loadString('${item.path}plugin.json'))
              as Map<String, dynamic>;
      final contributes = manifest['contributes'] as Map<String, dynamic>?;
      final components =
          contributes?['components'] as List<dynamic>? ?? const [];
      for (final raw in components) {
        final id = (raw as Map<String, dynamic>)['id'] as String;
        owners.putIfAbsent(id, () => <String>[]).add(item.id);
      }
    }

    final duplicates = owners.entries
        .where((entry) => entry.value.length > 1)
        .toList();
    expect(
      duplicates,
      isEmpty,
      reason: 'component ids must have a single owning plugin: $duplicates',
    );

    final registered = buildComponentRegistry().components
        .map((component) => component.id.value)
        .where((id) => !id.startsWith('generative.'))
        .toSet();
    expect(
      owners.keys.toSet(),
      registered,
      reason: 'manifest component contributions and registry must match',
    );
  });

  test(
    'disabling a plugin removes its manifest components from registry',
    () async {
      final items = await PluginsLocalCatalog().loadCompatible(
        appVersion: '0.1.0',
      );
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          pluginsListProvider.overrideWith(
            (ref) async => [
              for (final item in items)
                PluginListEntry(
                  directory: item,
                  enabled: item.id != OfficialPluginIds.todayCore,
                ),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);

      final registry = container.read(componentRegistryProvider);
      expect(
        registry.find(const ComponentId('daily.greeting')),
        isNull,
        reason: 'today-core 关闭后其组件不应注册',
      );
      expect(
        registry.find(const ComponentId('calendar.strip')),
        isNotNull,
        reason: '未关闭插件的组件照常注册',
      );
    },
  );

  test(
    'falls back to builtin defaults when manifests lack contributions',
    () async {
      final items = await PluginsLocalCatalog().loadCompatible(
        appVersion: '0.1.0',
      );
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          pluginsListProvider.overrideWith(
            (ref) async => [
              for (final item in items)
                PluginListEntry(
                  directory: _withoutComponents(item),
                  enabled: false,
                ),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);

      final registry = container.read(componentRegistryProvider);
      expect(
        registry.find(const ComponentId('daily.greeting')),
        isNotNull,
        reason: '缺少清单贡献信息时按内置默认注册，不能清空整个界面',
      );
    },
  );
}

PluginDirectoryItem _withoutComponents(PluginDirectoryItem item) {
  return PluginDirectoryItem(
    id: item.id,
    name: item.name,
    description: item.description,
    publisher: item.publisher,
    tier: item.tier,
    kind: item.kind,
    version: item.version,
    minAppVersion: item.minAppVersion,
    pluginApi: item.pluginApi,
    path: item.path,
    permissions: item.permissions,
    removable: item.removable,
    safetyCritical: item.safetyCritical,
    defaultEnabled: item.defaultEnabled,
  );
}
