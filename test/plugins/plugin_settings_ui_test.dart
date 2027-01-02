import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/pages/list.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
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

  testWidgets('switches plugin profile from settings', (tester) async {
    await pumpPage(tester);
    expect(find.text('默认组合'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-plugin-profile-tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plugin-profile-minimal')));
    await tester.pumpAndSettle();
    expect(find.text('精简组合'), findsOneWidget);
    expect(
      KvStore.instance.getOrNull<String>(PrefKeys.pluginProfileId),
      'minimal',
    );
  });

  testWidgets('lists and uninstalls an external plugin', (tester) async {
    final record = ExternalPluginRecord(
      directory: _directoryItem(),
      enabled: true,
      revision: 1,
      installedAt: DateTime.utc(2027, 1, 1),
    );
    await KvStore.instance.set(
      ExternalPluginStore.storageKey,
      jsonEncode([record.toJson()]),
    );
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpPage(tester);
    final tile = find.byKey(const Key('settings-external-plugin-$_pluginId'));
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('卸载「设置演示」？'), findsOneWidget);
    await tester.tap(find.text('卸载'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('settings-external-plugin-$_pluginId')),
      findsNothing,
    );
    expect(
      KvStore.instance.getOrNull<String>(ExternalPluginStore.storageKey),
      isNot(contains(_pluginId)),
    );
  });
}
