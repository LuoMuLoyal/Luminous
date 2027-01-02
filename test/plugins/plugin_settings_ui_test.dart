import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/data/plugin_settings_store.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/pages/list.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

const _pluginId = 'luminous.settings-demo';

PluginDirectoryItem _directoryItem() => const PluginDirectoryItem(
  id: _pluginId,
  name: {'zh-CN': '设置演示', 'en-US': 'Settings demo'},
  publisher: 'luminous',
  tier: PluginTier.official,
  kind: PluginKind.builtin,
  version: '1.0.0',
  minAppVersion: '0.1.0',
  pluginApi: '^1',
  path: 'plugins/luminous.settings-demo/',
  permissions: [PluginPermission(scope: 'settings.demo', reason: 'demo')],
  removable: true,
  safetyCritical: false,
  defaultEnabled: true,
  contributions: PluginContributions(
    settings: [
      PluginSettingContribution(
        key: 'enabledFlag',
        type: 'boolean',
        title: {'zh-CN': '开启增强', 'en-US': 'Enable boost'},
        defaultValue: false,
      ),
      PluginSettingContribution(
        key: 'mode',
        type: 'select',
        title: {'zh-CN': '运行模式', 'en-US': 'Mode'},
        defaultValue: 'a',
        options: [
          PluginSettingOption(
            value: 'a',
            label: {'zh-CN': '模式 A', 'en-US': 'Mode A'},
          ),
          PluginSettingOption(
            value: 'b',
            label: {'zh-CN': '模式 B', 'en-US': 'Mode B'},
          ),
        ],
      ),
      PluginSettingContribution(
        key: 'label',
        type: 'string',
        title: {'zh-CN': '自定义标签', 'en-US': 'Custom label'},
        defaultValue: '默认',
      ),
      PluginSettingContribution(
        key: 'limit',
        type: 'number',
        title: {'zh-CN': '上限', 'en-US': 'Limit'},
        defaultValue: 5,
      ),
    ],
  ),
);

void main() {
  setUp(() {
    KvTestStore.install();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pluginsListProvider.overrideWith(
            (ref) async => [
              PluginListEntry(directory: _directoryItem(), enabled: true),
            ],
          ),
        ],
        child: const TestForuiApp(home: PluginsSettingsPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders plugin setting tiles and persists edited values', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('开启增强'), findsOneWidget);
    expect(find.text('运行模式'), findsOneWidget);
    expect(find.text('模式 A'), findsOneWidget);
    expect(find.text('自定义标签'), findsOneWidget);
    expect(find.text('默认'), findsOneWidget);
    expect(find.text('上限'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('plugin-setting-$_pluginId-enabledFlag')),
    );
    await tester.pumpAndSettle();
    expect(
      PluginSettingsStore(
        KvStore.instance,
      ).read(_pluginId, _directoryItem().contributions.settings.first),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('plugin-setting-$_pluginId-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('模式 B'));
    await tester.pumpAndSettle();
    expect(find.text('模式 B'), findsOneWidget);
    expect(
      PluginSettingsStore(
        KvStore.instance,
      ).read(_pluginId, _directoryItem().contributions.settings[1]),
      'b',
    );

    await tester.tap(find.byKey(const Key('plugin-setting-$_pluginId-label')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '新标签');
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
    expect(find.text('新标签'), findsOneWidget);
    expect(
      PluginSettingsStore(
        KvStore.instance,
      ).read(_pluginId, _directoryItem().contributions.settings[2]),
      '新标签',
    );

    await tester.tap(find.byKey(const Key('plugin-setting-$_pluginId-limit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '12');
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
    expect(find.text('12'), findsOneWidget);
    expect(
      PluginSettingsStore(
        KvStore.instance,
      ).read(_pluginId, _directoryItem().contributions.settings[3]),
      12,
    );
  });
}
