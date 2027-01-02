import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/plugins/host_services.dart';
import 'package:luminous/core/plugins/bindings.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';

List<PluginListEntry> pluginEntriesWithFallback(
  AsyncValue<List<PluginListEntry>> asyncEntries,
) {
  final raw = asyncEntries.asData?.value;
  if (raw == null ||
      !raw.any((entry) => !entry.directory.contributions.isEmpty)) {
    return BundledPluginCatalog.entries;
  }
  return raw;
}

/// Synchronizes the host plugin kernel with the enabled manifest plugins.
///
/// Builtin host modules activate when their owning manifest is enabled and
/// unload (unwinding services, event listeners, tab pages, routes and action
/// handlers) when it is disabled.
final pluginRuntimeSyncProvider = Provider<PluginRuntime>((ref) {
  final runtime = ref.watch(pluginRuntimeProvider);
  final modules = ref.watch(hostPluginModulesProvider);
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final extraActivators = <String, List<void Function(PluginContext)>>{};
  for (final binding in ref.watch(hostPluginServiceBindersProvider)) {
    extraActivators
        .putIfAbsent(binding.pluginId, () => <void Function(PluginContext)>[])
        .add((context) => binding.bind(context, ref));
  }
  syncHostPluginModules(
    runtime: runtime,
    modules: modules,
    enabledPluginIds: {
      for (final entry in entries)
        if (entry.enabled) entry.directory.id,
    },
    extraActivators: extraActivators,
  );
  return runtime;
});

/// Opaque revision token that changes whenever the plugin list input changes.
///
/// Riverpod suppresses dependent notifications when a provider recomputes to an
/// identical object. The runtime and its bindings are stable instances mutated
/// in place, so consumers also watch this revision to rebuild after a live
/// enable/disable toggle.
final pluginRuntimeRevisionProvider = Provider<Object>((ref) {
  ref.watch(pluginsListProvider);
  return Object();
});

/// Current host bindings contributed by active builtin plugins.
final pluginBindingsProvider = Provider<PluginBindings>((ref) {
  ref.watch(pluginRuntimeRevisionProvider);
  return ref.watch(pluginRuntimeSyncProvider).bindings;
});

/// Convenience reader for an active plugin-provided service.
T? pluginServiceOrNull<T>(Ref ref, PluginServiceToken<T> token) {
  ref.watch(pluginRuntimeRevisionProvider);
  return ref.watch(pluginRuntimeSyncProvider).maybeService(token);
}

/// Routes contributed by active builtin host plugins.
final pluginHostRoutesProvider = Provider<List<RouteBase>>((ref) {
  ref.watch(pluginRuntimeRevisionProvider);
  final runtime = ref.watch(pluginRuntimeSyncProvider);
  return [
    for (final binding in runtime.bindings.routeBindings) ...binding.routes,
  ];
});

/// Host action handler bound by an active builtin or executable plugin.
final pluginActionHandlerProvider =
    Provider.family<PluginActionHandler?, String>((ref, actionId) {
      ref.watch(pluginRuntimeRevisionProvider);
      final runtime = ref.watch(pluginRuntimeSyncProvider);
      final builtin = runtime.bindings.actionHandler(actionId);
      if (builtin != null) return builtin;

      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      PluginDirectoryItem? owner;
      for (final entry in entries) {
        if (!entry.enabled) continue;
        if (entry.directory.contributions.actions.any(
          (action) => action.id == actionId,
        )) {
          owner = entry.directory;
          break;
        }
      }
      if (owner == null) return null;
      final pluginId = owner.id;
      final external = ref
          .watch(externalPluginsProvider)
          .where((record) => record.directory.id == pluginId)
          .firstOrNull;
      if (external == null ||
          !external.enabled ||
          external.executable == null) {
        return null;
      }
      return (context, arguments) async {
        await ref
            .read(externalPluginsProvider.notifier)
            .invokeExecutable(
              pluginId,
              'onAction',
              _encodeExecutableActionPayload(actionId, arguments),
            );
      };
    });

String _encodeExecutableActionPayload(
  String actionId,
  Map<String, Object?> arguments,
) {
  try {
    return jsonEncode(<String, Object?>{
      'action': actionId,
      'arguments': arguments,
    });
  } on JsonUnsupportedObjectError {
    return jsonEncode(<String, Object?>{
      'action': actionId,
      'arguments': <String, String>{
        for (final entry in arguments.entries)
          entry.key: entry.value?.toString() ?? '',
      },
    });
  }
}
