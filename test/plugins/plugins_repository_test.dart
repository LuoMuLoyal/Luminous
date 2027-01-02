import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/features/plugins/data/datasources/plugins_remote.dart';
import 'package:luminous/features/plugins/data/repositories/plugins.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

import '../helpers/task_either.dart';

class _FakePluginsRemote extends PluginsRemoteDataSource {
  _FakePluginsRemote() : super(api: lucent.PluginsApi(Dio()));

  lucent.PluginDirectoryResponse? directoryResponse;
  lucent.PluginInstallListResponse? installsResponse;
  lucent.PluginInstallResponse? saveResponse;
  String? lastSavedPluginId;
  lucent.SavePluginInstallRequest? lastSaveRequest;

  @override
  Future<lucent.PluginDirectoryResponse> listDirectory({
    required String appVersion,
  }) async {
    return directoryResponse ??
        lucent.PluginDirectoryResponse(items: const [], blocked: const []);
  }

  @override
  Future<lucent.PluginInstallListResponse> listInstalls() async {
    return installsResponse ??
        lucent.PluginInstallListResponse(items: const []);
  }

  @override
  Future<lucent.PluginInstallResponse> saveInstall({
    required String pluginId,
    required lucent.SavePluginInstallRequest request,
  }) async {
    lastSavedPluginId = pluginId;
    lastSaveRequest = request;
    return saveResponse!;
  }
}

lucent.PluginDirectoryResponseItems _directoryItem({
  required String id,
  bool defaultEnabled = true,
}) {
  return lucent.PluginDirectoryResponseItems(
    id: id,
    name: {'zh-CN': '测试插件', 'en-US': 'Test plugin'},
    description: {'zh-CN': '描述', 'en-US': 'Description'},
    publisher: 'luminous',
    tier: lucent.PluginDirectoryResponseItemsTierEnum.official,
    kind: lucent.PluginDirectoryResponseItemsKindEnum.builtin,
    version: '1.0.0',
    minAppVersion: '0.1.0',
    pluginApi: '^1',
    path: 'plugins/$id/',
    permissions: [
      lucent.PluginDirectoryResponseItemsPermissions(
        scope: 'device.camera',
        reason: '拍摄药盒',
        resources: const ['ocr-models'],
      ),
    ],
    removable: true,
    safetyCritical: false,
    defaultEnabled: defaultEnabled,
    network: lucent.PluginDirectoryResponseItemsNetwork(
      allowedDomains: const [],
    ),
    dependencies: lucent.PluginDirectoryResponseItemsDependencies(
      plugins: ['luminous.medicine-core'],
    ),
    contributions: lucent.PluginDirectoryResponseItemsContributions.fromJson({
      'components': <dynamic>[],
      'layoutTemplates': <dynamic>[],
      'skills': <dynamic>[],
      'connectors': <dynamic>[],
      'tools': <dynamic>[],
      'rules': <dynamic>[],
      'settings': <dynamic>[
        {
          'key': 'mode',
          'type': 'select',
          'title': {'zh-CN': '模式', 'en-US': 'Mode'},
          'defaultValue': 'a',
          'options': [
            {
              'value': 'a',
              'label': {'zh-CN': '模式 A', 'en-US': 'Mode A'},
            },
          ],
        },
      ],
      'models': <dynamic>[],
      'assets': <dynamic>[
        {'id': 'layout', 'path': 'layouts/default.json', 'kind': 'layout'},
      ],
      'tabs': <dynamic>[
        {
          'id': 'today',
          'path': '/',
          'title': {'zh-CN': '今日', 'en-US': 'Today'},
          'group': {'zh-CN': '日常', 'en-US': 'Daily'},
          'icon': 'house',
          'order': 0,
          'public': true,
        },
      ],
      'services': <dynamic>[
        {
          'id': 'demo.service',
          'title': {'zh-CN': '演示服务', 'en-US': 'Demo service'},
        },
      ],
      'routes': <dynamic>[
        {
          'id': 'demo.page',
          'path': '/plugin-demo',
          'title': {'zh-CN': '插件页面', 'en-US': 'Plugin page'},
          'component': 'demo.page_card',
          'public': true,
        },
      ],
      'actions': <dynamic>[
        {
          'id': 'scan.ocr',
          'title': {'zh-CN': 'OCR 识别', 'en-US': 'OCR scan'},
          'description': {'zh-CN': '药盒识别', 'en-US': 'Medicine box scan'},
        },
      ],
    }),
  );
}

void main() {
  late _FakePluginsRemote remote;
  late LucentPluginsRepository repository;

  setUp(() {
    remote = _FakePluginsRemote();
    repository = LucentPluginsRepository(dataSource: remote);
  });

  test('listDirectory maps official builtin entry and permissions', () async {
    remote.directoryResponse = lucent.PluginDirectoryResponse(
      items: [_directoryItem(id: OfficialPluginIds.ocr)],
      blocked: const [],
    );

    final items = await expectTaskRight(
      repository.listDirectory(appVersion: '0.1.0'),
    );

    expect(items, hasLength(1));
    final item = items.single;
    expect(item.id, OfficialPluginIds.ocr);
    expect(item.tier, PluginTier.official);
    expect(item.kind, PluginKind.builtin);
    expect(item.defaultEnabled, isTrue);
    expect(item.permissions, hasLength(1));
    expect(item.permissions.single.scope, 'device.camera');
    expect(item.permissions.single.resources, ['ocr-models']);
    expect(item.localizedName('zh-CN'), '测试插件');
    expect(item.contributions.settings.single.key, 'mode');
    expect(item.contributions.settings.single.type, 'select');
    expect(item.contributions.settings.single.defaultValue, 'a');
    expect(item.contributions.settings.single.options.single.value, 'a');
    expect(item.contributions.assets.single.id, 'layout');
    expect(item.contributions.assets.single.kind, 'layout');
    expect(item.dependencies.plugins, ['luminous.medicine-core']);
    expect(item.contributions.tabs.single.id, 'today');
    expect(item.contributions.tabs.single.order, 0);
    expect(item.contributions.tabs.single.group?['en-US'], 'Daily');
    expect(item.contributions.tabs.single.public, isTrue);
    expect(item.contributions.services.single.id, 'demo.service');
    expect(item.contributions.routes.single.id, 'demo.page');
    expect(item.contributions.routes.single.path, '/plugin-demo');
    expect(item.contributions.routes.single.public, isTrue);
    expect(item.contributions.actions.single.id, 'scan.ocr');
    expect(item.contributions.actions.single.title['zh-CN'], 'OCR 识别');
  });

  test('listInstalls maps revision and enabled', () async {
    remote.installsResponse = lucent.PluginInstallListResponse(
      items: [
        lucent.PluginInstallListResponseItems(
          pluginId: OfficialPluginIds.safetyTip,
          version: '1.0.0',
          enabled: false,
          revision: 3,
          updatedAt: '2099-01-01T00:00:00.000Z',
        ),
      ],
    );

    final items = await expectTaskRight(repository.listInstalls());
    expect(items, hasLength(1));
    expect(items.single.pluginId, OfficialPluginIds.safetyTip);
    expect(items.single.enabled, isFalse);
    expect(items.single.revision, 3);
  });

  test('saveInstall forwards ifVersion and returns mapped row', () async {
    remote.saveResponse = lucent.PluginInstallResponse(
      pluginId: OfficialPluginIds.ocr,
      version: '1.0.0',
      enabled: true,
      revision: 4,
      updatedAt: '2099-01-01T00:00:00.000Z',
    );

    final saved = await expectTaskRight(
      repository.saveInstall(
        pluginId: OfficialPluginIds.ocr,
        version: '1.0.0',
        enabled: true,
        ifVersion: 3,
      ),
    );

    expect(remote.lastSavedPluginId, OfficialPluginIds.ocr);
    expect(remote.lastSaveRequest?.enabled, isTrue);
    expect(remote.lastSaveRequest?.ifVersion, 3);
    expect(saved.revision, 4);
    expect(saved.enabled, isTrue);
  });
}
