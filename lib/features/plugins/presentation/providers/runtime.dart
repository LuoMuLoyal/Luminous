import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/plugins/bindings.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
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
  syncHostPluginModules(
    runtime: runtime,
    modules: modules,
    enabledPluginIds: {
      for (final entry in entries)
        if (entry.enabled) entry.directory.id,
    },
  );
  return runtime;
});

/// Revision signal fired when the kernel or its host bindings change.
class PluginRuntimeSignal extends Notifier<int> {
  @override
  int build() {
    final runtime = ref.watch(pluginRuntimeProvider);
    void bump() => state = state + 1;
    runtime.addListener(bump);
    runtime.bindings.addListener(bump);
    ref.onDispose(() {
      runtime.removeListener(bump);
      runtime.bindings.removeListener(bump);
    });
    return 0;
  }
}

final pluginRuntimeSignalProvider = NotifierProvider<PluginRuntimeSignal, int>(
  PluginRuntimeSignal.new,
);

/// Current host bindings contributed by active builtin plugins.
final pluginBindingsProvider = Provider<PluginBindings>((ref) {
  ref.watch(pluginRuntimeSyncProvider);
  ref.watch(pluginRuntimeSignalProvider);
  return ref.watch(pluginRuntimeProvider).bindings;
});

/// Convenience reader for an active plugin-provided service.
T? pluginServiceOrNull<T>(Ref ref, PluginServiceToken<T> token) {
  ref.watch(pluginRuntimeSignalProvider);
  return ref.watch(pluginRuntimeProvider).maybeService(token);
}

/// Routes contributed by active builtin host plugins.
final pluginHostRoutesProvider = Provider<List<RouteBase>>((ref) {
  final bindings = ref.watch(pluginBindingsProvider);
  return [for (final binding in bindings.routeBindings) ...binding.routes];
});

/// Host action handler bound by an active builtin plugin, if any.
final pluginActionHandlerProvider =
    Provider.family<PluginActionHandler?, String>((ref, actionId) {
      final bindings = ref.watch(pluginBindingsProvider);
      return bindings.actionHandler(actionId);
    });
