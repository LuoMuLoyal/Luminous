import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/plugins/bindings.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Ergonomic binding registrations on [PluginContext]. Every registration is
/// attached to the plugin's effect scope and unwinds on unload.
extension PluginContextBindings on PluginContext {
  void registerTabPage(String tabId, WidgetBuilder builder) {
    final dispose = runtime.bindings.registerTabPage(
      pluginId: pluginId,
      tabId: tabId,
      builder: builder,
    );
    addDisposer(dispose);
  }

  void registerRoutes(List<RouteBase> routes) {
    final dispose = runtime.bindings.registerRoutes(
      pluginId: pluginId,
      routes: routes,
    );
    addDisposer(dispose);
  }

  void registerActionHandler(String actionId, PluginActionHandler handler) {
    final dispose = runtime.bindings.registerActionHandler(
      pluginId: pluginId,
      actionId: actionId,
      handler: handler,
    );
    addDisposer(dispose);
  }
}
