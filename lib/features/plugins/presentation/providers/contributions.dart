import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';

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

/// Enabled plugin route contributions, validated and resolved to a component.
final pluginRoutesProvider = Provider<List<ResolvedPluginRoute>>((ref) {
  final asyncEntries = ref.watch(pluginsListProvider);
  final raw = asyncEntries.asData?.value;
  final entries =
      (raw == null ||
          !raw.any((entry) => !entry.directory.contributions.isEmpty))
      ? BundledPluginCatalog.entries
      : raw;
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
  final asyncEntries = ref.watch(pluginsListProvider);
  final raw = asyncEntries.asData?.value;
  final entries =
      (raw == null ||
          !raw.any((entry) => !entry.directory.contributions.isEmpty))
      ? BundledPluginCatalog.entries
      : raw;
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
