import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/plugins/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsPluginsRoute>(path: '/settings/ai/plugins')
class SettingsPluginsRoute extends GoRouteData with $SettingsPluginsRoute {
  const SettingsPluginsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const PluginsSettingsPage());
  }
}
