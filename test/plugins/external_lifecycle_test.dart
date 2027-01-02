import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/repositories/plugins.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/settings/presentation/providers/package_info.dart';
import 'package:luminous/features/shell/presentation/providers/active_tabs.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/kv_test_store.dart';

const _externalId = 'acme.demo-plugin';

PluginDirectoryItem _externalPlugin({
  String id = _externalId,
  PluginKind kind = PluginKind.declarative,
  bool removable = true,
  List<PluginPermission> permissions = const [
    PluginPermission(scope: 'demo.read', resources: ['demo'], reason: 'demo'),
  ],
}) {
  return PluginDirectoryItem(
    id: id,
    name: const {'zh-CN': '外部演示插件', 'en-US': 'External demo plugin'},
    publisher: 'acme',
    tier: PluginTier.community,
    kind: kind,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/ext/$id/',
    permissions: permissions,
    removable: removable,
    safetyCritical: false,
    defaultEnabled: false,
    contributions: const PluginContributions(
      components: [
        PluginComponentContribution(
          id: 'demo.card',
          surfaces: ['today'],
          sizes: ['regular'],
          render: {
            'engine': 'a2ui',
            'messages': [
              {
                'version': '1.0',
                'createSurface': {
                  'surfaceId': 'ignored',
                  'catalogId': 'ignored',
                },
              },
              {
                'version': '1.0',
                'updateComponents': {
                  'surfaceId': 'ignored',
                  'components': [
                    {
                      'id': 'root',
                      'component': 'Text',
                      'text': 'External plugin content',
                    },
                  ],
                },
              },
            ],
          },
        ),
      ],
      tabs: [
        PluginTabContribution(
          id: 'demo.tab',
          path: '/acme-demo',
          title: {'zh-CN': '外部页', 'en-US': 'External'},
          group: {'zh-CN': '扩展', 'en-US': 'Extensions'},
          order: 20,
          public: true,
        ),
      ],
      routes: [
        PluginRouteContribution(
          id: 'demo.route',
          path: '/acme-demo',
          title: {'zh-CN': '外部页', 'en-US': 'External'},
          component: 'demo.card',
          public: true,
        ),
      ],
      actions: [
        PluginActionContribution(
          id: 'demo.ping',
          title: {'zh-CN': '演示动作', 'en-US': 'Demo action'},
        ),
      ],
      settings: [
        PluginSettingContribution(
          key: 'enabledFlag',
          type: 'boolean',
          title: {'zh-CN': '开启', 'en-US': 'Enabled'},
          defaultValue: true,
        ),
      ],
    ),
  );
}

class _EmptyPluginsRepository implements PluginsRepository {
  @override
  TaskEither<LucentFailure, List<PluginDirectoryItem>> listDirectory({
    required String appVersion,
  }) => TaskEither.right(const []);

  @override
  TaskEither<LucentFailure, List<PluginInstallState>> listInstalls() =>
      TaskEither.right(const []);

  @override
  TaskEither<LucentFailure, PluginInstallState> saveInstall({
    required String pluginId,
    required String version,
    required bool enabled,
    int? ifVersion,
  }) => throw UnimplementedError();
}

List<Override> _overrides() {
  return [
    ...compositionProviderOverrides(),
    packageInfoProvider.overrideWith(
      (ref) async => PackageInfo(
        appName: 'Luminous',
        packageName: 'com.dev.luminous',
        version: '0.1.0',
        buildNumber: '1',
      ),
    ),
    pluginsRepositoryProvider.overrideWithValue(_EmptyPluginsRepository()),
  ];
}

Future<ProviderContainer> _container() async {
  final container = ProviderContainer(overrides: _overrides());
  addTearDown(container.dispose);
  await container.read(pluginsListProvider.future);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => KvTestStore.install());

  test(
    'external declarative plugin installs into tabs/routes/actions',
    () async {
      final container = await _container();
      final controller = container.read(externalPluginsProvider.notifier);
      expect(
        await controller.install(_externalPlugin()),
        ExternalPluginInstallStatus.installed,
      );

      final entries = await container.read(pluginsListProvider.future);
      final entry = entries.firstWhere(
        (item) => item.directory.id == _externalId,
      );
      expect(entry.enabled, isTrue);
      expect(container.read(pluginActionEnabledProvider('demo.ping')), isTrue);
      expect(
        container
            .read(pluginRoutesProvider)
            .any((route) => route.route.id == 'demo.route'),
        isTrue,
      );
      expect(
        container
            .read(activePluginTabsProvider)
            .any((tab) => tab.tab.id == 'demo.tab'),
        isTrue,
      );
      expect(
        container.read(activeTabRegistryProvider).map((tab) => tab.path),
        contains('/acme-demo'),
      );
    },
  );

  test('external plugin disable/reenable persists across containers', () async {
    final first = await _container();
    final controller = first.read(externalPluginsProvider.notifier);
    await controller.install(_externalPlugin());
    await controller.setEnabled(_externalId, false);

    var entries = await first.read(pluginsListProvider.future);
    expect(
      entries.firstWhere((item) => item.directory.id == _externalId).enabled,
      isFalse,
    );
    expect(first.read(pluginActionEnabledProvider('demo.ping')), isFalse);
    expect(
      first
          .read(activePluginTabsProvider)
          .any((tab) => tab.tab.id == 'demo.tab'),
      isFalse,
    );

    final second = await _container();
    expect(second.read(externalPluginsProvider).single.enabled, isFalse);
    entries = await second.read(pluginsListProvider.future);
    expect(
      entries.firstWhere((item) => item.directory.id == _externalId).enabled,
      isFalse,
    );
    await second
        .read(externalPluginsProvider.notifier)
        .setEnabled(_externalId, true);
    await second.read(pluginsListProvider.future);
    expect(second.read(pluginActionEnabledProvider('demo.ping')), isTrue);
  });

  test(
    'external plugin uninstall removes contributions and persistence',
    () async {
      final first = await _container();
      final controller = first.read(externalPluginsProvider.notifier);
      await controller.install(_externalPlugin());
      expect(await controller.uninstall(_externalId), isTrue);
      expect(controller.state, isEmpty);

      final entries = await first.read(pluginsListProvider.future);
      expect(entries.any((item) => item.directory.id == _externalId), isFalse);
      expect(first.read(pluginActionEnabledProvider('demo.ping')), isFalse);

      final second = await _container();
      expect(second.read(externalPluginsProvider), isEmpty);
      final reloaded = await second.read(pluginsListProvider.future);
      expect(reloaded.any((item) => item.directory.id == _externalId), isFalse);
    },
  );

  test(
    'external install validates reserved ids, kind, permissions and removability',
    () async {
      final container = await _container();
      final controller = container.read(externalPluginsProvider.notifier);
      expect(
        await controller.install(_externalPlugin(id: OfficialPluginIds.ocr)),
        ExternalPluginInstallStatus.reservedId,
      );
      expect(
        await controller.install(_externalPlugin(kind: PluginKind.builtin)),
        ExternalPluginInstallStatus.invalid,
      );
      expect(
        await controller.install(_externalPlugin(permissions: const [])),
        ExternalPluginInstallStatus.invalid,
      );
      expect(
        await controller.install(_externalPlugin(removable: false)),
        ExternalPluginInstallStatus.invalid,
      );
      expect(controller.state, isEmpty);
    },
  );

  test('package codec validates manifest and accepts inline assets', () async {
    const codec = ExternalPluginPackageCodec();
    final manifest = <String, dynamic>{
      'schemaVersion': 1,
      'id': 'acme.asset-plugin',
      'version': '1.0.0',
      'name': {'zh-CN': '资产插件', 'en-US': 'Asset plugin'},
      'publisher': {'id': 'acme', 'tier': 'community'},
      'kind': 'declarative',
      'host': {'pluginApi': '^1', 'minAppVersion': '0.1.0'},
      'distribution': {
        'removable': true,
        'safetyCritical': false,
        'defaultEnabled': false,
      },
      'permissions': [
        {'scope': 'demo.read', 'reason': 'demo'},
      ],
      'contributes': {
        'components': [
          {
            'id': 'demo.asset_card',
            'surfaces': ['today'],
            'render': {'engine': 'a2ui', 'entry': 'a2ui/card.json'},
          },
        ],
        'assets': [
          {'id': 'card', 'path': 'a2ui/card.json'},
        ],
      },
    };
    final wrapper = jsonEncode({
      'manifest': manifest,
      'assets': {
        'a2ui/card.json': jsonEncode([
          {
            'version': '1.0',
            'createSurface': {'surfaceId': 's', 'catalogId': 'c'},
          },
        ]),
      },
    });
    final parsed = await codec.parse(wrapper);
    expect(parsed.error, isNull);
    expect(parsed.package?.directory.id, 'acme.asset-plugin');
    expect(parsed.package?.directory.publisher, 'acme');
    expect(parsed.package?.assets.keys, ['a2ui/card.json']);

    final invalid = await codec.parse(
      jsonEncode({
        'manifest': {'schemaVersion': 1, 'id': 'acme.broken'},
      }),
    );
    expect(invalid.package, isNull);
    expect(invalid.error, isNotNull);
  });

  test('external install validates inline assets and sha256', () async {
    final container = await _container();
    final controller = container.read(externalPluginsProvider.notifier);
    final content = jsonEncode([
      {'version': '1.0'},
    ]);
    final digest = sha256.convert(utf8.encode(content)).toString();
    final directory = _externalPlugin().copyWith(
      contributions: _externalPlugin().contributions.copyWith(
        components: [
          const PluginComponentContribution(
            id: 'demo.asset_card',
            render: {'engine': 'a2ui', 'entry': 'a2ui/card.json'},
          ),
        ],
        assets: [
          PluginAssetContribution(
            id: 'card',
            path: 'a2ui/card.json',
            kind: 'a2ui',
            sha256: digest,
          ),
        ],
      ),
    );
    expect(
      await controller.install(directory),
      ExternalPluginInstallStatus.invalid,
    );
    expect(
      await controller.install(directory, assets: {'a2ui/card.json': '{}'}),
      ExternalPluginInstallStatus.invalid,
    );
    expect(
      await controller.install(directory, assets: {'a2ui/card.json': content}),
      ExternalPluginInstallStatus.installed,
    );
    final record = controller.state.single;
    expect(record.assets['a2ui/card.json'], content);
  });

  test(
    'external package codec rejects executable packages fail-closed',
    () async {
      const codec = ExternalPluginPackageCodec();
      final manifest = <String, dynamic>{
        'schemaVersion': 1,
        'id': 'acme.exec-plugin',
        'version': '1.0.0',
        'name': {'zh-CN': '可执行插件', 'en-US': 'Executable plugin'},
        'publisher': {'id': 'acme', 'tier': 'community'},
        'kind': 'declarative',
        'host': {'pluginApi': '^1', 'minAppVersion': '0.1.0'},
        'distribution': {
          'removable': true,
          'safetyCritical': false,
          'defaultEnabled': false,
        },
        'permissions': [
          {'scope': 'demo.read', 'reason': 'demo'},
        ],
        'contributes': {
          'assets': [
            {'id': 'code', 'path': 'runtime/main.wasm'},
          ],
        },
      };

      final builtin = await codec.parse(
        jsonEncode({...manifest, 'kind': 'builtin'}),
      );
      expect(builtin.package, isNull);
      expect(builtin.error, contains('only declarative plugins are supported'));

      final extraSection = await codec.parse(
        jsonEncode({
          'manifest': manifest,
          'executable': {'runtime': 'quickjs'},
        }),
      );
      expect(extraSection.package, isNull);
      expect(extraSection.error, contains('unsupported package section'));

      final executableAsset = await codec.parse(
        jsonEncode({
          'manifest': manifest,
          'assets': {'runtime/main.wasm': 'not-text-code'},
        }),
      );
      expect(executableAsset.package, isNull);
      expect(executableAsset.error, contains('looks executable'));
    },
  );
}
