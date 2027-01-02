import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plugins/data/bundled_catalog.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_dependencies.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/scan/presentation/providers/ocr.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/presentation/providers/active_tabs.dart';

List<PluginListEntry> _entries({Set<String> disabled = const <String>{}}) {
  return resolvePluginDependencies([
    for (final item in BundledPluginCatalog.items)
      PluginListEntry(
        directory: item,
        enabled: item.defaultEnabled && !disabled.contains(item.id),
      ),
  ]);
}

List<Override> _overrides({Set<String> disabled = const <String>{}}) {
  return [
    ...compositionProviderOverrides(),
    pluginsListProvider.overrideWith(
      (ref) async => _entries(disabled: disabled),
    ),
  ];
}

Future<ProviderContainer> _container({
  Set<String> disabled = const <String>{},
}) async {
  final container = ProviderContainer(
    overrides: _overrides(disabled: disabled),
  );
  addTearDown(container.dispose);
  await container.read(pluginsListProvider.future);
  return container;
}

void main() {
  test('tabs and host routes derive from enabled plugin manifests', () async {
    final container = await _container();
    final tabs = container.read(activePluginTabsProvider);
    expect(tabs.map((entry) => entry.tab.id), [
      'today',
      'record',
      'medicine',
      'review',
      'mine',
      'assistant',
    ]);
    expect(tabs.last.tab.defaultVisible, isFalse);
    expect(container.read(activeTabRegistryProvider).map((tab) => tab.path), [
      '/',
      '/record',
      '/medicine',
      '/review',
      '/mine',
      '/assistant',
    ]);

    final capabilityPlugins = container
        .read(pluginBindingsProvider)
        .routeBindings
        .map((binding) => binding.pluginId)
        .toSet();
    expect(capabilityPlugins, contains(OfficialPluginIds.settingsCore));
    expect(capabilityPlugins, contains(OfficialPluginIds.authCore));
    expect(capabilityPlugins, contains(OfficialPluginIds.pluginsCore));
  });

  test('initial location falls back to first enabled plugin tab', () {
    expect(
      resolveInitialLocation(
        onboardingCompleted: false,
        enabledTabPaths: const ['/record'],
      ),
      '/onboarding',
    );
    expect(
      resolveInitialLocation(
        onboardingCompleted: true,
        enabledTabPaths: const ['/record', '/medicine'],
      ),
      '/record',
    );
    expect(
      resolveInitialLocation(
        onboardingCompleted: true,
        enabledTabPaths: const ['/', '/record'],
      ),
      '/',
    );
    expect(
      resolveInitialLocation(
        onboardingCompleted: true,
        enabledTabPaths: const [],
      ),
      '/',
    );
  });

  test('tab contributions carry manifest group metadata', () async {
    final container = await _container();
    final tabs = container.read(activePluginTabsProvider);
    expect(
      tabs.firstWhere((entry) => entry.tab.id == 'today').tab.group?['zh-CN'],
      '日常',
    );
    expect(
      tabs
          .firstWhere((entry) => entry.tab.id == 'medicine')
          .tab
          .group?['en-US'],
      'Knowledge',
    );
    expect(
      tabs.firstWhere((entry) => entry.tab.id == 'mine').tab.group?['en-US'],
      'Account',
    );
  });

  test(
    'disabling a core plugin withdraws its tab, routes and components',
    () async {
      final container = await _container(
        disabled: {OfficialPluginIds.medicineCore},
      );
      expect(
        container.read(activeTabRegistryProvider).map((tab) => tab.id),
        isNot(contains(const TabId('medicine'))),
      );
      expect(
        container.read(pluginBindingsProvider).tabBuilder('medicine'),
        isNull,
      );
      expect(
        container
            .read(pluginBindingsProvider)
            .routeBindings
            .map((binding) => binding.pluginId),
        isNot(contains(OfficialPluginIds.medicineCore)),
      );
      expect(
        container.read(pluginBindingsProvider).routeBindings.length,
        lessThan(
          (await _container())
              .read(pluginBindingsProvider)
              .routeBindings
              .length,
        ),
      );
      expect(
        container
            .read(componentRegistryProvider)
            .find(const ComponentId('drug_box.inventory')),
        isNull,
      );
    },
  );

  test(
    'disabling the plugin manager plugin withdraws its host route',
    () async {
      final container = await _container(
        disabled: {OfficialPluginIds.pluginsCore},
      );
      expect(
        container
            .read(pluginBindingsProvider)
            .routeBindings
            .map((binding) => binding.pluginId),
        isNot(contains(OfficialPluginIds.pluginsCore)),
      );
    },
  );

  test(
    'plugin dependencies disable dependents when a dependency is off',
    () async {
      final enabled = await _container();
      expect(enabled.read(pluginActionEnabledProvider('scan.ocr')), isTrue);

      final disabled = await _container(
        disabled: {OfficialPluginIds.medicineCore},
      );
      expect(disabled.read(pluginActionEnabledProvider('scan.ocr')), isFalse);
      expect(disabled.read(pluginActionHandlerProvider('scan.ocr')), isNull);
      expect(
        disabled
            .read(pluginRuntimeSyncProvider)
            .isActive(OfficialPluginIds.ocr),
        isFalse,
      );
    },
  );

  test('action contribution and host handler are both reversible', () async {
    final enabled = await _container();
    expect(enabled.read(pluginActionEnabledProvider('scan.ocr')), isTrue);
    expect(enabled.read(pluginActionHandlerProvider('scan.ocr')), isNotNull);

    final disabled = await _container(disabled: {OfficialPluginIds.ocr});
    expect(disabled.read(pluginActionEnabledProvider('scan.ocr')), isFalse);
    expect(disabled.read(pluginActionHandlerProvider('scan.ocr')), isNull);
  });

  test('OCR plugin provides a swap-ready capability service', () async {
    final container = await _container();
    final runtime = container.read(pluginRuntimeSyncProvider);
    expect(runtime.providerOf(ocrServiceToken), OfficialPluginIds.ocr);
    expect(runtime.service(ocrServiceToken), isNotNull);

    final disabled = await _container(disabled: {OfficialPluginIds.ocr});
    final disabledRuntime = disabled.read(pluginRuntimeSyncProvider);
    expect(disabledRuntime.providerOf(ocrServiceToken), isNull);
    expect(disabledRuntime.maybeService(ocrServiceToken), isNull);
  });

  test(
    'plugin kernel active set mirrors enabled host plugin modules',
    () async {
      final container = await _container();
      final runtime = container.read(pluginRuntimeSyncProvider);
      expect(runtime.isActive(OfficialPluginIds.todayCore), isTrue);
      expect(runtime.isActive(OfficialPluginIds.ocr), isTrue);
      expect(runtime.isActive(OfficialPluginIds.safetyTip), isFalse);

      final disabled = await _container(
        disabled: {OfficialPluginIds.todayCore},
      );
      final disabledRuntime = disabled.read(pluginRuntimeSyncProvider);
      expect(disabledRuntime.isActive(OfficialPluginIds.todayCore), isFalse);
    },
  );

  test('live plugin toggle rebuilds kernel and bindings', () async {
    var current = _entries();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(activeTabRegistryProvider).map((tab) => tab.path),
      contains('/'),
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .isActive(OfficialPluginIds.todayCore),
      isTrue,
    );

    current = _entries(disabled: {OfficialPluginIds.todayCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(activeTabRegistryProvider).map((tab) => tab.path),
      isNot(contains('/')),
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .isActive(OfficialPluginIds.todayCore),
      isFalse,
    );

    current = _entries(disabled: {OfficialPluginIds.ocr});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(container.read(pluginActionHandlerProvider('scan.ocr')), isNull);
    expect(
      container.read(pluginRuntimeSyncProvider).isActive(OfficialPluginIds.ocr),
      isFalse,
    );

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .isActive(OfficialPluginIds.todayCore),
      isTrue,
    );
    expect(container.read(pluginActionHandlerProvider('scan.ocr')), isNotNull);
  });

  test('isolated container without overrides still boots bundled tabs', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(activeTabRegistryProvider), isNotEmpty);
    expect(
      container.read(pluginBindingsProvider).tabBuilder('today'),
      isNotNull,
    );
  });
}
