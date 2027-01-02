import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Host implementation handler for a plugin-declared action id.
typedef PluginActionHandler =
    Future<void> Function(BuildContext context, Map<String, Object?> arguments);

/// Registration of a host page builder for a manifest tab contribution.
@immutable
class PluginTabPageBinding {
  const PluginTabPageBinding({
    required this.pluginId,
    required this.tabId,
    required this.builder,
  });

  final String pluginId;
  final String tabId;
  final WidgetBuilder builder;
}

/// Routes registered by one builtin plugin activation.
@immutable
class PluginRouteBinding {
  const PluginRouteBinding({required this.pluginId, required this.routes});

  final String pluginId;
  final List<RouteBase> routes;
}

/// Host handler bound to a manifest action contribution.
@immutable
class PluginActionBinding {
  const PluginActionBinding({
    required this.pluginId,
    required this.actionId,
    required this.handler,
  });

  final String pluginId;
  final String actionId;
  final PluginActionHandler handler;
}

/// Reversible host bindings contributed by active builtin plugin modules.
///
/// Manifests declare public contributions (tabs/routes/actions); builtin host
/// modules bind executable implementations through [PluginContext]. Bindings
/// unwind when the owning plugin unloads, so disabling a plugin removes its
/// pages, routes and action handlers together.
class PluginBindings extends ChangeNotifier {
  final Map<String, PluginTabPageBinding> _tabPages =
      <String, PluginTabPageBinding>{};
  final List<PluginRouteBinding> _routes = <PluginRouteBinding>[];
  final Map<String, PluginActionBinding> _actionHandlers =
      <String, PluginActionBinding>{};

  Map<String, PluginTabPageBinding> get tabPages =>
      Map<String, PluginTabPageBinding>.unmodifiable(_tabPages);

  List<PluginRouteBinding> get routeBindings =>
      List<PluginRouteBinding>.unmodifiable(_routes);

  Map<String, PluginActionBinding> get actionHandlers =>
      Map<String, PluginActionBinding>.unmodifiable(_actionHandlers);

  WidgetBuilder? tabBuilder(String tabId) => _tabPages[tabId]?.builder;

  PluginActionHandler? actionHandler(String actionId) =>
      _actionHandlers[actionId]?.handler;

  /// Binds [builder] to [tabId]. Returns a disposer that restores the previous
  /// binding when this registration is unloaded.
  void Function() registerTabPage({
    required String pluginId,
    required String tabId,
    required WidgetBuilder builder,
  }) {
    final previous = _tabPages[tabId];
    final binding = PluginTabPageBinding(
      pluginId: pluginId,
      tabId: tabId,
      builder: builder,
    );
    _tabPages[tabId] = binding;
    notifyListeners();
    return () {
      if (!identical(_tabPages[tabId], binding)) return;
      if (previous == null) {
        _tabPages.remove(tabId);
      } else {
        _tabPages[tabId] = previous;
      }
      notifyListeners();
    };
  }

  /// Adds [routes] for [pluginId] until the returned disposer runs.
  void Function() registerRoutes({
    required String pluginId,
    required List<RouteBase> routes,
  }) {
    final binding = PluginRouteBinding(pluginId: pluginId, routes: routes);
    _routes.add(binding);
    notifyListeners();
    return () {
      if (!_routes.remove(binding)) return;
      notifyListeners();
    };
  }

  /// Binds an executable [handler] to a manifest action id.
  void Function() registerActionHandler({
    required String pluginId,
    required String actionId,
    required PluginActionHandler handler,
  }) {
    final previous = _actionHandlers[actionId];
    final binding = PluginActionBinding(
      pluginId: pluginId,
      actionId: actionId,
      handler: handler,
    );
    _actionHandlers[actionId] = binding;
    notifyListeners();
    return () {
      if (!identical(_actionHandlers[actionId], binding)) return;
      if (previous == null) {
        _actionHandlers.remove(actionId);
      } else {
        _actionHandlers[actionId] = previous;
      }
      notifyListeners();
    };
  }
}
