import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/features/plugins/data/bundled_composition.dart';
import 'package:luminous/features/plugins/domain/entities/composition.dart';
import 'package:luminous/features/plugins/domain/services/plugin_composition.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';

import '../helpers/kv_test_store.dart';

PluginBundle _bundle(String id, List<PluginBundleEntry> entries) {
  return PluginBundle(
    schemaVersion: 1,
    id: id,
    name: {'en-US': id},
    entries: entries,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('profile stacks bundles in order and applies patches last', () {
    final bundles = {
      'a': _bundle('a', const [
        PluginBundleEntry(pluginId: 'p1'),
        PluginBundleEntry(pluginId: 'p2'),
      ]),
      'b': _bundle('b', const [
        PluginBundleEntry(pluginId: 'p2', enabled: false),
        PluginBundleEntry(pluginId: 'p3'),
      ]),
    };
    const profile = PluginProfile(
      schemaVersion: 1,
      id: 'custom',
      name: {'en-US': 'Custom'},
      bundles: ['a', 'b', 'missing'],
      patches: [
        PluginProfilePatch(pluginId: 'p1', enabled: false),
        PluginProfilePatch(pluginId: 'p3', remove: true),
        PluginProfilePatch(pluginId: 'p4'),
      ],
    );

    final result = resolvePluginComposition(profile: profile, bundles: bundles);
    expect(result.errors, ['unknown bundle: missing']);
    expect(result.layers, [
      'bundle:a',
      'bundle:b',
      'patch:p1',
      'patch:p3',
      'patch:p4',
    ]);
    expect(result.enabledByPlugin, {'p1': false, 'p2': false, 'p4': true});
    expect(result.enabledByPlugin.containsKey('p3'), isFalse);
  });

  test(
    'default profile matches manifest defaults for every official plugin',
    () {
      final profile = BundledPluginComposition.profilesById['default'];
      expect(profile, isNotNull);
      final result = resolvePluginComposition(
        profile: profile!,
        bundles: BundledPluginComposition.bundlesById,
      );
      expect(result.errors, isEmpty);
      for (final item in BundledPluginCatalog.items) {
        expect(
          result.enabledByPlugin[item.id] ?? false,
          item.defaultEnabled,
          reason: item.id,
        );
      }
    },
  );

  test('minimal profile overrides bundle layers via patches', () {
    final profile = BundledPluginComposition.profilesById['minimal'];
    expect(profile, isNotNull);
    final result = resolvePluginComposition(
      profile: profile!,
      bundles: BundledPluginComposition.bundlesById,
    );
    expect(result.errors, isEmpty);
    expect(result.enabledByPlugin['luminous.ocr'], isFalse);
    expect(result.enabledByPlugin['luminous.search-core'], isFalse);
    expect(result.enabledByPlugin['luminous.lifestyle-rules'], isFalse);
    expect(result.enabledByPlugin['luminous.today-core'], isTrue);
    expect(
      result.enabledByPlugin.containsKey('luminous.assistant-core'),
      isFalse,
    );
    expect(result.enabledByPlugin.containsKey('luminous.models-core'), isFalse);
  });

  test('generated bundles and profiles match bundled JSON assets', () async {
    for (final bundle in BundledPluginComposition.bundles) {
      final raw = await rootBundle.loadString(
        'plugins/bundles/${bundle.id}.json',
      );
      expect(
        PluginBundle.fromJson(jsonDecode(raw) as Map<String, Object?>),
        bundle,
        reason: bundle.id,
      );
    }
    for (final profile in BundledPluginComposition.profiles) {
      final raw = await rootBundle.loadString(
        'plugins/profiles/${profile.id}.json',
      );
      expect(
        PluginProfile.fromJson(jsonDecode(raw) as Map<String, Object?>),
        profile,
        reason: profile.id,
      );
    }
  });

  test('selected profile persists through the KV store', () async {
    final store = KvTestStore.install();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(pluginProfileSelectionProvider), 'default');
    expect(container.read(pluginProfileProvider).id, 'default');

    await container
        .read(pluginProfileSelectionProvider.notifier)
        .select('minimal');
    expect(container.read(pluginProfileProvider).id, 'minimal');
    expect(store.getOrNull<String>(PrefKeys.pluginProfileId), 'minimal');
    expect(
      container.read(pluginCompositionProvider).enabledByPlugin['luminous.ocr'],
      isFalse,
    );

    final reloaded = ProviderContainer();
    addTearDown(reloaded.dispose);
    expect(reloaded.read(pluginProfileSelectionProvider), 'minimal');
    expect(reloaded.read(pluginProfileProvider).id, 'minimal');
  });

  test('unknown selected profile falls back to default template', () async {
    KvTestStore.install(seed: {PrefKeys.pluginProfileId: 'does-not-exist'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(pluginProfileSelectionProvider), 'does-not-exist');
    expect(container.read(pluginProfileProvider).id, 'default');
  });
}
