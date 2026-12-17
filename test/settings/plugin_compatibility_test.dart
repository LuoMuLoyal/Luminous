import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/domain/services/plugin_compatibility.dart';

void main() {
  const versions = [
    PluginIndexVersion(
      version: '2.0.0',
      minAppVersion: '1.0.0',
      pluginApi: '^1',
      path: 'plugins/demo/',
    ),
    PluginIndexVersion(
      version: '1.0.0',
      minAppVersion: '0.1.0',
      pluginApi: '^1',
      path: 'plugins/demo/',
    ),
  ];

  test('selectCompatibleVersion falls back when latest needs newer app', () {
    final chosen = selectCompatibleVersion(
      versions: versions,
      appVersion: '0.1.0',
      hostPluginApi: kHostPluginApi,
      blockedVersions: const {},
    );
    expect(chosen?.version, '1.0.0');
  });

  test('selectCompatibleVersion prefers newest compatible', () {
    final chosen = selectCompatibleVersion(
      versions: versions,
      appVersion: '1.5.0',
      hostPluginApi: kHostPluginApi,
      blockedVersions: const {},
    );
    expect(chosen?.version, '2.0.0');
  });

  test('selectCompatibleVersion drops blocked versions', () {
    final chosen = selectCompatibleVersion(
      versions: versions,
      appVersion: '1.5.0',
      hostPluginApi: kHostPluginApi,
      blockedVersions: const {'2.0.0'},
    );
    expect(chosen?.version, '1.0.0');
  });
}
