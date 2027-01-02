import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/plugins/data/plugin_assets.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

PluginDirectoryItem _plugin(
  List<PluginAssetContribution> assets, {
  String id = 'luminous.assets-demo',
}) {
  return PluginDirectoryItem(
    id: id,
    name: const {'en-US': 'Assets demo'},
    publisher: 'luminous',
    tier: PluginTier.official,
    kind: PluginKind.builtin,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/luminous.today-focus-layout/',
    permissions: const [],
    removable: true,
    safetyCritical: false,
    defaultEnabled: false,
    contributions: PluginContributions(assets: assets),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads a declared asset and verifies sha256', () async {
    const path = 'plugins/luminous.today-focus-layout/layouts/today-focus.json';
    final raw = await rootBundle.loadString(path);
    final digest = sha256.convert(utf8.encode(raw)).toString();
    final plugin = _plugin([
      PluginAssetContribution(
        id: 'focus-layout',
        path: 'layouts/today-focus.json',
        kind: 'layout',
        sha256: digest,
      ),
    ]);

    const loader = PluginAssetLoader();
    expect(loader.findAsset(plugin, 'focus-layout')?.kind, 'layout');
    expect(await loader.loadText(plugin, 'focus-layout'), raw);
  });

  test('rejects sha256 mismatch, unknown ids and escaping paths', () async {
    const loader = PluginAssetLoader();
    final badHash = _plugin([
      const PluginAssetContribution(
        id: 'layout',
        path: 'layouts/today-focus.json',
        sha256:
            '0000000000000000000000000000000000000000000000000000000000000000',
      ),
    ]);
    await _expectStateError(() => loader.loadText(badHash, 'layout'));
    await _expectStateError(() => loader.loadText(badHash, 'missing'));
    final traversal = _plugin([
      const PluginAssetContribution(id: 'escape', path: '../outside.json'),
    ]);
    expect(
      () =>
          loader.resolvePath(traversal, traversal.contributions.assets.single),
      throwsA(isA<ArgumentError>()),
    );
    final absolute = _plugin([
      const PluginAssetContribution(id: 'absolute', path: '/etc/passwd'),
    ]);
    expect(
      () => loader.resolvePath(absolute, absolute.contributions.assets.single),
      throwsA(isA<ArgumentError>()),
    );
  });
}

Future<void> _expectStateError(Future<Object?> Function() action) async {
  try {
    await action();
  } on StateError {
    return;
  }
  fail('expected StateError');
}
