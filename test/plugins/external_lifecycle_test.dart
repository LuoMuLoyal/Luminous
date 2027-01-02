import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/repositories/plugins.dart';
import 'package:luminous/features/plugins/domain/services/plugin_capabilities.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';
import 'package:luminous/features/settings/presentation/providers/package_info.dart';
import 'package:luminous/features/shell/presentation/providers/active_tabs.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';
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

class _FakeBuildContext extends Mock implements BuildContext {}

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

List<Override> _overrides({
  PluginSignatureVerifier? verifier,
  ExecutablePluginLoader? executableLoader,
  List<ExecutablePluginCapability>? hostCapabilities,
}) {
  return [
    ...compositionProviderOverrides(),
    if (verifier != null)
      pluginSignatureVerifierProvider.overrideWithValue(verifier),
    if (executableLoader != null)
      pluginExecutableLoaderProvider.overrideWithValue(executableLoader),
    if (hostCapabilities != null)
      pluginHostCapabilitiesProvider.overrideWithValue(hostCapabilities),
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

Future<ProviderContainer> _container({
  PluginSignatureVerifier? verifier,
  ExecutablePluginLoader? executableLoader,
  List<ExecutablePluginCapability>? hostCapabilities,
}) async {
  final container = ProviderContainer(
    overrides: _overrides(
      verifier: verifier,
      executableLoader: executableLoader,
      hostCapabilities: hostCapabilities,
    ),
  );
  addTearDown(container.dispose);
  await container.read(pluginsListProvider.future);
  return container;
}

class _FakeExecutableSession implements ExecutablePluginSession {
  _FakeExecutableSession(this.pluginId);

  @override
  final String pluginId;
  bool closed = false;
  int closeCalls = 0;
  final List<(String, String)> invocations = <(String, String)>[];

  @override
  Future<String> invoke(String functionName, String inputJson) async {
    if (closed) throw StateError('session closed');
    invocations.add((functionName, inputJson));
    return '{"function":"$functionName"}';
  }

  @override
  Future<void> close() async {
    closeCalls++;
    closed = true;
  }
}

class _FakeExecutableLoader implements ExecutablePluginLoader {
  bool reject = false;
  int loadCalls = 0;
  final List<ExecutablePluginPackageRequest> requests =
      <ExecutablePluginPackageRequest>[];
  final List<_FakeExecutableSession> sessions = <_FakeExecutableSession>[];

  @override
  Future<ExecutablePluginLoadResult> load(
    ExecutablePluginPackageRequest request,
  ) async {
    loadCalls++;
    requests.add(request);
    if (reject) {
      return const ExecutablePluginLoadRejected('runtime rejected');
    }
    final session = _FakeExecutableSession(request.pluginId);
    sessions.add(session);
    return ExecutablePluginLoadAccepted(session);
  }
}

const String _execSource = '''
globalThis.lumenPlugin = {
  activate() { return JSON.stringify({ready: true}); },
  add(input) {
    const value = JSON.parse(input);
    return JSON.stringify({sum: value.a + value.b});
  }
};
''';

Map<String, dynamic> _executableManifest({
  bool includeExecutePermission = true,
  bool includeCapabilityPermission = false,
}) {
  return <String, dynamic>{
    'schemaVersion': 1,
    'id': 'acme.exec-plugin',
    'version': '1.0.0',
    'name': {'zh-CN': '可执行演示', 'en-US': 'Executable demo'},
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
      if (includeExecutePermission)
        {
          'scope': 'plugin.execute',
          'resources': ['javascript'],
          'reason': 'run isolated executable module',
        },
      if (includeCapabilityPermission)
        {
          'scope': 'plugin.capability',
          'resources': ['storage.kv'],
          'reason': 'use plugin-scoped storage',
        },
    ],
    'contributes': {
      'components': [
        {
          'id': 'demo.exec_card',
          'surfaces': ['today'],
          'sizes': ['regular'],
          'render': {
            'engine': 'a2ui',
            'messages': [
              {
                'version': '1.0',
                'createSurface': {'surfaceId': 's', 'catalogId': 'c'},
              },
            ],
          },
        },
      ],
      'actions': [
        {
          'id': 'demo.exec_action',
          'title': {'zh-CN': '执行', 'en-US': 'Run'},
        },
      ],
    },
  };
}

Future<({Ed25519 algorithm, KeyPair keyPair})> _newSigningKey() async {
  final algorithm = Ed25519();
  final keyPair = await algorithm.newKeyPair();
  return (algorithm: algorithm, keyPair: keyPair);
}

Future<PluginSignatureVerifier> _verifierForKey(
  KeyPair keyPair, {
  String keyId = 'test-key',
}) async {
  final publicKey = await keyPair.extractPublicKey() as SimplePublicKey;
  return PluginSignatureVerifier(trustedKeys: {keyId: publicKey.bytes});
}

Future<ExternalPluginPackage> _signedExecutablePackage({
  required Ed25519 algorithm,
  required KeyPair keyPair,
  String keyId = 'test-key',
  String source = _execSource,
  String? signatureOverride,
  bool includeExecutePermission = true,
  bool includeCapabilityPermission = false,
  Map<String, dynamic>? manifest,
}) async {
  const codec = ExternalPluginPackageCodec();
  final pluginManifest =
      manifest ??
      _executableManifest(
        includeExecutePermission: includeExecutePermission,
        includeCapabilityPermission: includeCapabilityPermission,
      );
  final executable = <String, dynamic>{
    'runtime': 'javascript',
    'entrypoint': 'activate',
    'source': source,
    'signatureAlgorithm': 'ed25519',
    'signatureKeyId': keyId,
    'signatureValue': base64Encode(List<int>.filled(64, 0)),
  };
  final probe = await codec.parse(
    jsonEncode({
      'manifest': pluginManifest,
      'assets': <String, String>{},
      'executable': executable,
    }),
  );
  if (probe.package == null) {
    throw StateError('probe package parse failed: ${probe.error}');
  }
  final payload = canonicalPluginPackagePayload(
    directory: probe.package!.directory,
    assets: probe.package!.assets,
    executable: probe.package!.executable!,
  );
  final signature =
      signatureOverride ??
      base64Encode(
        (await algorithm.sign(utf8.encode(payload), keyPair: keyPair)).bytes,
      );
  final parsed = await codec.parse(
    jsonEncode({
      'manifest': pluginManifest,
      'assets': <String, String>{},
      'executable': {...executable, 'signatureValue': signature},
    }),
  );
  if (parsed.package == null) {
    throw StateError('signed package parse failed: ${parsed.error}');
  }
  return parsed.package!;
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
    'external package codec validates executable packages fail-closed',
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
          'native': {'library': 'libplugin.so'},
        }),
      );
      expect(extraSection.package, isNull);
      expect(extraSection.error, contains('unsupported package section'));

      final malformedExecutable = await codec.parse(
        jsonEncode({
          'manifest': manifest,
          'executable': {'runtime': 'quickjs'},
        }),
      );
      expect(malformedExecutable.package, isNull);
      expect(malformedExecutable.error, contains('executable.entrypoint'));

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

  test(
    'installs, activates, disables, re-enables and uninstalls executable plugin',
    () async {
      final key = await _newSigningKey();
      final verifier = await _verifierForKey(key.keyPair);
      final loader = _FakeExecutableLoader();
      final container = await _container(
        verifier: verifier,
        executableLoader: loader,
      );
      final package = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
      );
      final controller = container.read(externalPluginsProvider.notifier);
      expect(
        await controller.installPackage(package),
        ExternalPluginInstallStatus.installed,
      );
      expect(loader.loadCalls, 1);
      expect(loader.requests.single.pluginId, 'acme.exec-plugin');
      expect(controller.hasExecutableSession('acme.exec-plugin'), isTrue);
      final firstSession = loader.sessions.single;
      expect(
        await controller.invokeExecutable('acme.exec-plugin', 'add', '{"a":1}'),
        '{"function":"add"}',
      );
      expect(firstSession.invocations.single, ('add', '{"a":1}'));

      var entries = await container.read(pluginsListProvider.future);
      expect(
        entries
            .firstWhere((item) => item.directory.id == 'acme.exec-plugin')
            .enabled,
        isTrue,
      );
      expect(
        container.read(pluginActionEnabledProvider('demo.exec_action')),
        isTrue,
      );
      final actionHandler = container.read(
        pluginActionHandlerProvider('demo.exec_action'),
      );
      expect(actionHandler, isNotNull);
      await actionHandler!(_FakeBuildContext(), {'source': 'test'});
      expect(firstSession.invocations.length, 2);
      final actionCall = firstSession.invocations.last;
      expect(actionCall.$1, 'onAction');
      expect(jsonDecode(actionCall.$2), {
        'action': 'demo.exec_action',
        'arguments': {'source': 'test'},
      });

      expect(await controller.setEnabled('acme.exec-plugin', false), isTrue);
      expect(firstSession.closed, isTrue);
      expect(controller.hasExecutableSession('acme.exec-plugin'), isFalse);
      entries = await container.read(pluginsListProvider.future);
      expect(
        entries
            .firstWhere((item) => item.directory.id == 'acme.exec-plugin')
            .enabled,
        isFalse,
      );
      expect(
        container.read(pluginActionEnabledProvider('demo.exec_action')),
        isFalse,
      );
      expect(
        container.read(pluginActionHandlerProvider('demo.exec_action')),
        isNull,
      );

      expect(await controller.setEnabled('acme.exec-plugin', true), isTrue);
      expect(loader.loadCalls, 2);
      expect(controller.hasExecutableSession('acme.exec-plugin'), isTrue);
      final secondSession = loader.sessions.last;
      expect(secondSession.closed, isFalse);
      entries = await container.read(pluginsListProvider.future);
      expect(
        entries
            .firstWhere((item) => item.directory.id == 'acme.exec-plugin')
            .enabled,
        isTrue,
      );
      expect(
        container.read(pluginActionEnabledProvider('demo.exec_action')),
        isTrue,
      );

      expect(await controller.uninstall('acme.exec-plugin'), isTrue);
      expect(secondSession.closed, isTrue);
      expect(controller.hasExecutableSession('acme.exec-plugin'), isFalse);
      entries = await container.read(pluginsListProvider.future);
      expect(
        entries.any((item) => item.directory.id == 'acme.exec-plugin'),
        isFalse,
      );
    },
  );

  test(
    'rejects executable plugin without valid signature, permission or runtime',
    () async {
      final key = await _newSigningKey();
      final goodVerifier = await _verifierForKey(key.keyPair);
      final loader = _FakeExecutableLoader();
      final container = await _container(
        verifier: goodVerifier,
        executableLoader: loader,
      );
      final controller = container.read(externalPluginsProvider.notifier);

      final untrustedPackage = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
      );
      final untrustedContainer = await _container(
        verifier: PluginSignatureVerifier(trustedKeys: const {}),
        executableLoader: loader,
      );
      expect(
        await untrustedContainer
            .read(externalPluginsProvider.notifier)
            .installPackage(untrustedPackage),
        ExternalPluginInstallStatus.untrustedKey,
      );

      final invalidSignature = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
        signatureOverride: base64Encode(List<int>.filled(64, 7)),
      );
      expect(
        await controller.installPackage(invalidSignature),
        ExternalPluginInstallStatus.signatureInvalid,
      );

      final missingPermission = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
        includeExecutePermission: false,
      );
      expect(
        await controller.installPackage(missingPermission),
        ExternalPluginInstallStatus.invalid,
      );

      final signedPackage = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
      );
      final executable = signedPackage.executable!;
      final tampered = ExternalPluginExecutable(
        runtime: executable.runtime,
        entrypoint: executable.entrypoint,
        source: '${executable.source}\n// tampered',
        signatureAlgorithm: executable.signatureAlgorithm,
        signatureKeyId: executable.signatureKeyId,
        signatureValue: executable.signatureValue,
      );
      expect(
        await controller.install(
          signedPackage.directory,
          assets: signedPackage.assets,
          executable: tampered,
        ),
        ExternalPluginInstallStatus.signatureInvalid,
      );

      loader.reject = true;
      expect(
        await controller.installPackage(signedPackage),
        ExternalPluginInstallStatus.executableUnavailable,
      );
      expect(controller.state, isEmpty);
      expect(loader.loadCalls, 1);
    },
  );

  test('restores persisted executable sessions on startup', () async {
    final key = await _newSigningKey();
    final verifier = await _verifierForKey(key.keyPair);
    final firstLoader = _FakeExecutableLoader();
    final first = await _container(
      verifier: verifier,
      executableLoader: firstLoader,
    );
    final package = await _signedExecutablePackage(
      algorithm: key.algorithm,
      keyPair: key.keyPair,
    );
    expect(
      await first
          .read(externalPluginsProvider.notifier)
          .installPackage(package),
      ExternalPluginInstallStatus.installed,
    );

    final secondLoader = _FakeExecutableLoader();
    final second = await _container(
      verifier: verifier,
      executableLoader: secondLoader,
    );
    second.read(externalPluginsProvider);
    await Future<void>.delayed(Duration.zero);
    await second
        .read(externalPluginsProvider.notifier)
        .restoreExecutableSessions();
    expect(secondLoader.loadCalls, 1);
    expect(
      second
          .read(externalPluginsProvider.notifier)
          .hasExecutableSession('acme.exec-plugin'),
      isTrue,
    );
  });

  test(
    'executable plugin receives only permission-granted host capabilities',
    () async {
      final key = await _newSigningKey();
      final verifier = await _verifierForKey(key.keyPair);
      final grantedLoader = _FakeExecutableLoader();
      final capability = ExecutablePluginCapability(
        id: 'storage.kv',
        permissionScope: 'plugin.capability',
        permissionResources: const ['storage.kv'],
        handler: (pluginId, method, payload) async => '{"ok":true}',
      );
      final grantedContainer = await _container(
        verifier: verifier,
        executableLoader: grantedLoader,
        hostCapabilities: [capability],
      );
      final grantedPackage = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
        includeCapabilityPermission: true,
      );
      expect(
        await grantedContainer
            .read(externalPluginsProvider.notifier)
            .installPackage(grantedPackage),
        ExternalPluginInstallStatus.installed,
      );
      expect(grantedLoader.requests.single.hostCapabilities.keys, [
        'storage.kv',
      ]);
      expect(
        await grantedContainer
            .read(externalPluginsProvider.notifier)
            .uninstall('acme.exec-plugin'),
        isTrue,
      );

      final deniedLoader = _FakeExecutableLoader();
      final deniedContainer = await _container(
        verifier: verifier,
        executableLoader: deniedLoader,
        hostCapabilities: [capability],
      );
      final deniedPackage = await _signedExecutablePackage(
        algorithm: key.algorithm,
        keyPair: key.keyPair,
      );
      expect(
        await deniedContainer
            .read(externalPluginsProvider.notifier)
            .installPackage(deniedPackage),
        ExternalPluginInstallStatus.installed,
      );
      expect(deniedLoader.requests.single.hostCapabilities, isEmpty);
    },
  );
}
