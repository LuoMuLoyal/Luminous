import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/domain/entities/tab_definition.dart';
import 'package:luminous/features/shell/presentation/tab.dart';

/// One enabled plugin tab contribution with its host page binding.
@immutable
class ActivePluginTab {
  const ActivePluginTab({
    required this.plugin,
    required this.tab,
    required this.builder,
  });

  final PluginDirectoryItem plugin;
  final PluginTabContribution tab;
  final WidgetBuilder builder;
}

/// Tab contributions from enabled plugins that have a bound host page.
final activePluginTabsProvider = Provider<List<ActivePluginTab>>((ref) {
  final bindings = ref.watch(pluginBindingsProvider);
  final tabs = ref.watch(pluginTabsProvider);
  return [
    for (final resolved in tabs)
      if (bindings.tabBuilder(resolved.tab.id) case final builder?)
        ActivePluginTab(
          plugin: resolved.plugin,
          tab: resolved.tab,
          builder: builder,
        ),
  ];
});

/// Runtime tab registry derived from active plugin tab contributions.
final activeTabRegistryProvider = Provider<List<TabDefinition>>((ref) {
  final tabs = ref.watch(activePluginTabsProvider);
  return [
    for (var i = 0; i < tabs.length; i++)
      TabDefinition(
        id: TabId(tabs[i].tab.id),
        path: tabs[i].tab.path,
        branchIndex: i,
        defaultVisible: tabs[i].tab.defaultVisible,
        isSpecial: tabs[i].tab.special,
      ),
  ];
});

final activeTabDefaultOrderProvider = Provider<List<TabId>>((ref) {
  return [for (final tab in ref.watch(activeTabRegistryProvider)) tab.id];
});

final activeTabStylesProvider = Provider<Map<TabId, ShellTabStyle>>((ref) {
  final tabs = ref.watch(activePluginTabsProvider);
  return {
    for (final entry in tabs)
      TabId(entry.tab.id): ShellTabStyle.fromContribution(
        entry.tab,
        fallback: ShellTabStyle.of(TabId(entry.tab.id)),
      ),
  };
});

final activeTabBuildersProvider = Provider<Map<TabId, WidgetBuilder>>((ref) {
  final tabs = ref.watch(activePluginTabsProvider);
  return {for (final entry in tabs) TabId(entry.tab.id): entry.builder};
});

final activeTabPathsProvider = Provider<Set<String>>((ref) {
  final tabs = ref.watch(activePluginTabsProvider);
  return {
    for (final entry in tabs)
      if (entry.tab.public) entry.tab.path,
  };
});
