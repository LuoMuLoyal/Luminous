import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';

/// One route contribution resolved against its owning plugin and component.
@immutable
class ResolvedPluginRoute {
  const ResolvedPluginRoute({
    required this.plugin,
    required this.route,
    required this.component,
  });

  final PluginDirectoryItem plugin;
  final PluginRouteContribution route;
  final PluginComponentContribution component;
}

/// One tab contribution resolved against its owning plugin manifest.
@immutable
class ResolvedPluginTab {
  const ResolvedPluginTab({required this.plugin, required this.tab});

  final PluginDirectoryItem plugin;
  final PluginTabContribution tab;
}

/// Enabled plugin tab contributions, validated and ordered by manifest order.
final pluginTabsProvider = Provider<List<ResolvedPluginTab>>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final indexed = <({int index, ResolvedPluginTab item})>[];
  final seenIds = <String>{};
  final seenPaths = <String>{};
  var index = 0;
  for (final entry in entries) {
    if (!entry.enabled) continue;
    for (final tab in entry.directory.contributions.tabs) {
      if (!tab.path.startsWith('/') ||
          tab.path.contains('..') ||
          !seenIds.add(tab.id) ||
          !seenPaths.add(tab.path)) {
        continue;
      }
      indexed.add((
        index: index++,
        item: ResolvedPluginTab(plugin: entry.directory, tab: tab),
      ));
    }
  }
  indexed.sort((a, b) {
    final orderA = a.item.tab.order ?? 1 << 20;
    final orderB = b.item.tab.order ?? 1 << 20;
    final byOrder = orderA.compareTo(orderB);
    return byOrder != 0 ? byOrder : a.index.compareTo(b.index);
  });
  return [for (final entry in indexed) entry.item];
});

/// Enabled plugin route contributions, validated and resolved to a component.
final pluginRoutesProvider = Provider<List<ResolvedPluginRoute>>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final routes = <ResolvedPluginRoute>[];
  final seenIds = <String>{};
  final seenPaths = <String>{};
  for (final entry in entries) {
    if (!entry.enabled) continue;
    for (final route in entry.directory.contributions.routes) {
      if (!route.path.startsWith('/') ||
          route.path.contains('..') ||
          !seenIds.add(route.id) ||
          !seenPaths.add(route.path)) {
        continue;
      }
      PluginComponentContribution? component;
      for (final candidate in entry.directory.contributions.components) {
        if (candidate.id == route.component) {
          component = candidate;
          break;
        }
      }
      if (component == null) continue;
      routes.add(
        ResolvedPluginRoute(
          plugin: entry.directory,
          route: route,
          component: component,
        ),
      );
    }
  }
  return routes;
});

/// Enabled plugin action contributions keyed by action id.
final pluginActionsProvider = Provider<Map<String, PluginActionContribution>>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final actions = <String, PluginActionContribution>{};
  for (final entry in entries) {
    if (!entry.enabled) continue;
    for (final action in entry.directory.contributions.actions) {
      actions.putIfAbsent(action.id, () => action);
    }
  }
  return actions;
});

/// Whether an enabled plugin currently contributes [actionId].
final pluginActionEnabledProvider = Provider.family<bool, String>(
  (ref, actionId) => ref.watch(pluginActionsProvider).containsKey(actionId),
);
