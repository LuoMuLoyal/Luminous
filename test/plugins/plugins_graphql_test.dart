import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucent_api/lucent_api.dart' as lucent;
import 'package:luminous/core/network/graphql/gateway.dart';
import 'package:luminous/features/plugins/data/datasources/plugins_remote.dart';
import 'package:luminous/features/plugins/data/repositories/plugins.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/task_either.dart';

class _GraphqlAdapter implements HttpClientAdapter {
  _GraphqlAdapter(this.handler);

  final Map<String, dynamic> Function(Map<String, dynamic> body) handler;
  final List<Map<String, dynamic>> requests = <Map<String, dynamic>>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = Map<String, dynamic>.from(options.data as Map);
    requests.add(body);
    return ResponseBody.fromString(
      jsonEncode(handler(body)),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

Map<String, dynamic> _directoryPayload() => <String, dynamic>{
  'data': <String, dynamic>{
    'listPluginDirectory': <String, dynamic>{
      'blocked': <dynamic>[],
      'items': <dynamic>[
        <String, dynamic>{
          'defaultEnabled': true,
          'description': <String, dynamic>{
            'zh-CN': '说明',
            'en-US': 'Description',
          },
          'id': 'luminous.ocr',
          'kind': 'BUILTIN',
          'minAppVersion': '0.1.0',
          'name': <String, dynamic>{'zh-CN': '识图', 'en-US': 'OCR'},
          'path': 'plugins/luminous.ocr/',
          'permissions': <dynamic>[
            <String, dynamic>{
              'reason': '识别药盒',
              'resources': <String>['ocr-models'],
              'scope': 'device.camera',
            },
          ],
          'pluginApi': '^1',
          'publisher': 'luminous',
          'removable': true,
          'safetyCritical': false,
          'sha256': null,
          'signature': null,
          'tier': 'OFFICIAL',
          'version': '1.0.0',
          'network': {
            'allowedDomains': <String>['example.com'],
          },
          'dependencies': <String, dynamic>{
            'plugins': <String>['luminous.medicine-core'],
          },
          'contributions': <String, dynamic>{
            'components': <dynamic>[
              <String, dynamic>{
                'id': 'calendar.heatmap',
                'surfaces': <String>['record'],
                'sizes': <String>['COMPACT', 'REGULAR', 'WIDE'],
                'render': <String, dynamic>{'engine': 'a2ui'},
                'configSchema': null,
                'data': <dynamic>[],
              },
            ],
            'layoutTemplates': <dynamic>[],
            'skills': <dynamic>[],
            'connectors': <dynamic>[],
            'tools': <dynamic>[],
            'rules': <dynamic>[],
            'settings': <dynamic>[],
            'models': <dynamic>[],
            'assets': <dynamic>[],
            'services': <dynamic>[
              <String, dynamic>{
                'id': 'demo.service',
                'title': <String, dynamic>{
                  'zh-CN': '演示服务',
                  'en-US': 'Demo service',
                },
                'description': null,
              },
            ],
          },
        },
      ],
    },
  },
};

Map<String, dynamic> _installPayload() => <String, dynamic>{
  'data': <String, dynamic>{
    'listPluginInstalls': <String, dynamic>{
      'items': <dynamic>[
        <String, dynamic>{
          'enabled': false,
          'pluginId': 'luminous.safety-tip',
          'revision': 3,
          'updatedAt': '2026-12-23T00:00:00.000Z',
          'version': '1.0.0',
        },
      ],
    },
  },
};

Map<String, dynamic> _savePayload() => <String, dynamic>{
  'data': <String, dynamic>{
    'savePluginInstall': <String, dynamic>{
      'enabled': true,
      'pluginId': 'luminous.ocr',
      'revision': 4,
      'updatedAt': '2026-12-23T00:00:00.000Z',
      'version': '1.0.0',
    },
  },
};

void main() {
  late _GraphqlAdapter adapter;
  late Dio dio;
  late LucentPluginsRepository repository;

  setUp(() {
    adapter = _GraphqlAdapter((body) {
      final query = body['query'] as String;
      if (query.contains('listPluginDirectory')) return _directoryPayload();
      if (query.contains('listPluginInstalls')) return _installPayload();
      if (query.contains('savePluginInstall')) return _savePayload();
      return <String, dynamic>{
        'errors': <dynamic>[
          <String, dynamic>{
            'message': 'Unknown operation',
            'extensions': <String, dynamic>{'code': 'VALIDATION_FAILED'},
          },
        ],
      };
    });
    dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = adapter;
    repository = LucentPluginsRepository(
      dataSource: PluginsRemoteDataSource(
        api: lucent.PluginsApi(dio),
        graphql: GraphqlGateway(dio: dio),
      ),
    );
  });

  test('listDirectory reads the generated GraphQL directory shape', () async {
    final items = await expectTaskRight(
      repository.listDirectory(appVersion: '0.1.0'),
    );
    expect(adapter.requests.single['variables'], {'appVersion': '0.1.0'});
    expect(items, hasLength(1));
    final item = items.single;
    expect(item.id, 'luminous.ocr');
    expect(item.name['zh-CN'], '识图');
    expect(item.tier, PluginTier.official);
    expect(item.kind, PluginKind.builtin);
    expect(item.permissions.single.scope, 'device.camera');
    expect(item.permissions.single.resources, ['ocr-models']);
    expect(item.network.allowedDomains, ['example.com']);
    expect(item.dependencies.plugins, ['luminous.medicine-core']);
    expect(item.contributions.componentIds, ['calendar.heatmap']);
    expect(item.contributions.services, hasLength(1));
    expect(item.contributions.components.single.render?['engine'], 'a2ui');
  });

  test('listInstalls reads the generated GraphQL install list', () async {
    final items = await expectTaskRight(repository.listInstalls());
    expect(items, hasLength(1));
    expect(items.single.pluginId, 'luminous.safety-tip');
    expect(items.single.revision, 3);
    expect(items.single.enabled, isFalse);
  });

  test('saveInstall writes through the GraphQL mutation', () async {
    final saved = await expectTaskRight(
      repository.saveInstall(
        pluginId: 'luminous.ocr',
        version: '1.0.0',
        enabled: true,
        ifVersion: 3,
      ),
    );
    expect(adapter.requests.single['operationName'], isNull);
    expect(adapter.requests.single['variables'], {
      'pluginId': 'luminous.ocr',
      'savePluginInstallRequestInput': {
        'enabled': true,
        'ifVersion': 3,
        'version': '1.0.0',
      },
    });
    expect(saved.revision, 4);
    expect(saved.enabled, isTrue);
  });

  test('GraphQL errors map to LucentFailure with stable code', () async {
    final failingAdapter = _GraphqlAdapter(
      (_) => <String, dynamic>{
        'errors': <dynamic>[
          <String, dynamic>{
            'message': 'Plugin not found',
            'extensions': <String, dynamic>{
              'code': 'RESOURCE_NOT_FOUND',
              'status': 404,
            },
          },
        ],
      },
    );
    final failingDio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = failingAdapter;
    final failingRepository = LucentPluginsRepository(
      dataSource: PluginsRemoteDataSource(
        api: lucent.PluginsApi(failingDio),
        graphql: GraphqlGateway(dio: failingDio),
      ),
    );
    final failure = await expectTaskLeft(failingRepository.listInstalls());
    expect(failure.code, 'RESOURCE_NOT_FOUND');
    expect(failure.statusCode, 404);
    expect(failure.kind, LucentFailureKind.business);
  });
}
