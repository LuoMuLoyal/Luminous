import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';

import '../helpers/test_forui_app.dart';

const _componentId = ComponentId('demo.a2ui_card');

PluginDirectoryItem _directoryItem() => const PluginDirectoryItem(
  id: 'luminous.demo-declarative',
  name: {'en-US': 'Demo declarative'},
  publisher: 'luminous',
  tier: PluginTier.official,
  kind: PluginKind.declarative,
  version: '1.0.0',
  minAppVersion: '0.1.0',
  pluginApi: '^1',
  path: 'plugins/luminous.demo-declarative/',
  permissions: [PluginPermission(scope: 'record.read', reason: 'demo')],
  removable: true,
  safetyCritical: false,
  defaultEnabled: false,
  contributions: PluginContributions(
    components: [
      PluginComponentContribution(
        id: 'demo.a2ui_card',
        surfaces: ['record'],
        sizes: ['regular'],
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
                    'text': 'Hello from a declarative plugin',
                  },
                ],
              },
            },
          ],
        },
      ),
    ],
  ),
);

List<Override> _overrides() => [
  ...compositionProviderOverrides(),
  pluginsListProvider.overrideWith(
    (ref) async => [
      PluginListEntry(directory: _directoryItem(), enabled: true),
    ],
  ),
];

void main() {
  testWidgets(
    'manifest-declared A2UI component registers, mounts and renders',
    (tester) async {
      final container = ProviderContainer(overrides: _overrides());
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);

      final registry = container.read(componentRegistryProvider);
      expect(registry.find(_componentId), isNotNull);

      final catalog = container.read(surfaceCatalogProvider);
      expect(catalog.ownedBy(SurfaceId.record), contains(_componentId));

      const layout = SurfaceLayout(
        placements: [ComponentPlacement(id: _componentId)],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestForuiApp(
            home: ComponentHost(surface: SurfaceId.record, layout: layout),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hello from a declarative plugin'), findsOneWidget);
    },
  );
}
