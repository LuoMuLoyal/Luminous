import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/plugins/route_page.dart';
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

/// Tab contributions from enabled plugins with a host page or declarative
/// route matching the tab path.
final activePluginTabsProvider = Provider<List<ActivePluginTab>>((ref) {
  ref.watch(pluginRuntimeRevisionProvider);
  final bindings = ref.watch(pluginRuntimeSyncProvider).bindings;
  final tabs = ref.watch(pluginTabsProvider);
  final routes = ref.watch(pluginRoutesProvider);
  final resolved = <ActivePluginTab>[];
  for (final tab in tabs) {
    final hostBuilder = bindings.tabBuilder(tab.tab.id);
    if (hostBuilder != null) {
      resolved.add(
        ActivePluginTab(plugin: tab.plugin, tab: tab.tab, builder: hostBuilder),
      );
      continue;
    }
    for (final route in routes) {
      if (route.plugin.id == tab.plugin.id &&
          route.route.path == tab.tab.path) {
        resolved.add(
          ActivePluginTab(
            plugin: tab.plugin,
            tab: tab.tab,
            builder: (_) => PluginRoutePage(resolved: route),
          ),
        );
        break;
      }
    }
  }
  return resolved;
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
