import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/composition/plugins/host_services.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/core/plugins/host_services.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/features/plugins/data/bundled_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_dependencies.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';

import '../helpers/kv_test_store.dart';

List<PluginListEntry> _entries({Set<String> disabled = const <String>{}}) {
  return resolvePluginDependencies([
    for (final item in BundledPluginCatalog.items)
      PluginListEntry(
        directory: item,
        enabled: item.defaultEnabled && !disabled.contains(item.id),
      ),
  ]);
}

List<Override> _overrides({
  List<HostServiceBinding> bindings = const [],
  Set<String> disabled = const <String>{},
}) {
  return [
    ...compositionProviderOverrides(),
    hostPluginServiceBindersProvider.overrideWith(
      (ref) => bindings.isEmpty ? _defaultBindings() : bindings,
    ),
    pluginsListProvider.overrideWith(
      (ref) async => _entries(disabled: disabled),
    ),
  ];
}

List<HostServiceBinding> _defaultBindings() => [
  HostServiceBinding(
    pluginId: OfficialPluginIds.storageCore,
    bind: (context, ref) {
      context.provide(kvStoreToken, const DeferredKvStoreService());
    },
  ),
];

void main() {
  setUp(() => KvTestStore.install());

  test(
    'storage capability is provided by a replaceable plugin service',
    () async {
      final customStore = MemoryKvStore();
      final container = ProviderContainer(
        overrides: _overrides(
          bindings: [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, customStore);
              },
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);

      expect(identical(container.read(kvStoreProvider), customStore), isTrue);
      final store = container.read(pluginSettingsStoreProvider);
      const setting = PluginSettingContribution(
        key: 'mode',
        type: 'select',
        title: {'en-US': 'Mode'},
      );
      await store.write('luminous.demo', setting, 'fast');
      expect(
        customStore.snapshot()['plugin.luminous.demo.settings.mode'],
        'fast',
      );

      final disabled = ProviderContainer(
        overrides: _overrides(
          bindings: [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, customStore);
              },
            ),
          ],
          disabled: {OfficialPluginIds.storageCore},
        ),
      );
      addTearDown(disabled.dispose);
      await disabled.read(pluginsListProvider.future);
      Object? error;
      try {
        disabled.read(kvStoreProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      expect(
        disabled.read(pluginRuntimeSyncProvider).maybeService(kvStoreToken),
        isNull,
      );
    },
  );

  test(
    'default storage binder persists plugin settings and restores on re-enable',
    () async {
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => _defaultBindings(),
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(container.read(kvStoreProvider), isA<DeferredKvStoreService>());

      final store = container.read(pluginSettingsStoreProvider);
      const setting = PluginSettingContribution(
        key: 'flag',
        type: 'boolean',
        title: {'en-US': 'Flag'},
      );
      await store.write('luminous.demo', setting, true);
      expect(
        KvStore.instance.getOrNull<bool>('plugin.luminous.demo.settings.flag'),
        isTrue,
      );

      current = _entries(disabled: {OfficialPluginIds.storageCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      Object? error;
      try {
        container.read(kvStoreProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(container.read(kvStoreProvider), isA<DeferredKvStoreService>());
      expect(
        container
            .read(pluginSettingsStoreProvider)
            .read('luminous.demo', setting),
        isTrue,
      );
    },
  );
}
