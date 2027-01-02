import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/composition/plugins/route_page.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/shell/presentation/providers/active_tabs.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

PluginDirectoryItem _routePlugin() => const PluginDirectoryItem(
  id: 'luminous.routes-demo',
  name: {'zh-CN': '路由演示', 'en-US': 'Routes demo'},
  publisher: 'luminous',
  tier: PluginTier.official,
  kind: PluginKind.declarative,
  version: '1.0.0',
  minAppVersion: '0.1.0',
  pluginApi: '^1',
  path: 'plugins/luminous.routes-demo/',
  permissions: [PluginPermission(scope: 'demo.read', reason: 'demo')],
  removable: true,
  safetyCritical: false,
  defaultEnabled: true,
  contributions: PluginContributions(
    components: [
      PluginComponentContribution(
        id: 'demo.page_card',
        render: {
          'engine': 'a2ui',
          'messages': [
            {
              'version': '1.0',
              'createSurface': {'surfaceId': 'ignored', 'catalogId': 'ignored'},
            },
            {
              'version': '1.0',
              'updateComponents': {
                'surfaceId': 'ignored',
                'components': [
                  {
                    'id': 'root',
                    'component': 'Column',
                    'children': ['message'],
                  },
                  {
                    'id': 'message',
                    'component': 'Text',
                    'text': 'Hello from a plugin route',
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
        path: '/plugin-demo',
        title: {'zh-CN': '插件页面', 'en-US': 'Plugin page'},
        group: {'zh-CN': '扩展', 'en-US': 'Extensions'},
        order: 10,
        public: true,
      ),
    ],
    routes: [
      PluginRouteContribution(
        id: 'demo.page',
        path: '/plugin-demo',
        title: {'zh-CN': '插件页面', 'en-US': 'Plugin page'},
        component: 'demo.page_card',
        public: true,
      ),
    ],
    actions: [
      PluginActionContribution(
        id: 'demo.action',
        title: {'zh-CN': '演示动作', 'en-US': 'Demo action'},
      ),
    ],
  ),
);

List<Override> _overrides({bool enabled = true}) => [
  ...compositionProviderOverrides(),
  pluginsListProvider.overrideWith(
    (ref) async => [
      PluginListEntry(directory: _routePlugin(), enabled: enabled),
    ],
  ),
];

void main() {
  setUp(() => KvTestStore.install());

  test(
    'enabled plugin contributes routes and actions; disabled withdraws',
    () async {
      final enabledContainer = ProviderContainer(overrides: _overrides());
      addTearDown(enabledContainer.dispose);
      await enabledContainer.read(pluginsListProvider.future);

      final routes = enabledContainer.read(pluginRoutesProvider);
      expect(routes, hasLength(1));
      expect(routes.single.route.path, '/plugin-demo');
      expect(routes.single.component.id, 'demo.page_card');
      final activeTabs = enabledContainer.read(activePluginTabsProvider);
      expect(activeTabs, hasLength(1));
      expect(activeTabs.single.tab.id, 'demo.tab');
      expect(
        enabledContainer.read(pluginActionEnabledProvider('demo.action')),
        isTrue,
      );
      expect(
        enabledContainer.read(pluginActionEnabledProvider('scan.ocr')),
        isFalse,
      );

      final enabledRouter = enabledContainer.read(appRouterProvider);
      final shell = enabledRouter.configuration.routes
          .whereType<StatefulShellRoute>()
          .single;
      expect(shell.branches, hasLength(1));
      expect(
        (shell.branches.single.routes.single as GoRoute).path,
        '/plugin-demo',
      );
      expect(
        isPublicLocation(
          '/plugin-demo',
          extraPublicPrefixes: const ['/plugin-demo'],
        ),
        isTrue,
      );

      final disabledContainer = ProviderContainer(
        overrides: _overrides(enabled: false),
      );
      addTearDown(disabledContainer.dispose);
      await disabledContainer.read(pluginsListProvider.future);
      expect(disabledContainer.read(pluginRoutesProvider), isEmpty);
      expect(
        disabledContainer.read(pluginActionEnabledProvider('demo.action')),
        isFalse,
      );
      expect(disabledContainer.read(activePluginTabsProvider), isEmpty);
      final disabledRouter = disabledContainer.read(appRouterProvider);
      expect(
        disabledRouter.configuration.routes
            .whereType<StatefulShellRoute>()
            .isEmpty,
        isTrue,
      );
    },
  );

  test('bundled OCR plugin contributes scan.ocr action by default', () async {
    final container = ProviderContainer(
      overrides: compositionProviderOverrides(),
    );
    addTearDown(container.dispose);
    expect(container.read(pluginActionEnabledProvider('scan.ocr')), isTrue);
    expect(container.read(pluginActionsProvider)['scan.ocr']?.id, 'scan.ocr');
  });

  testWidgets('plugin route page renders its declarative component', (
    tester,
  ) async {
    final container = ProviderContainer(overrides: _overrides());
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    final resolved = container.read(pluginRoutesProvider).single;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestForuiApp(home: PluginRoutePage(resolved: resolved)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('插件页面'), findsOneWidget);
    expect(find.text('Hello from a plugin route'), findsOneWidget);
  });
}
