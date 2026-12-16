import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/models/presentation/pages/add.dart';
import 'package:luminous/features/models/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsModelsRoute>(
  path: '/settings/ai/models',
  routes: [TypedGoRoute<SettingsModelsAddRoute>(path: 'add')],
)
class SettingsModelsRoute extends GoRouteData with $SettingsModelsRoute {
  const SettingsModelsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ModelsSettingsPage());
  }
}

class SettingsModelsAddRoute extends GoRouteData with $SettingsModelsAddRoute {
  const SettingsModelsAddRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ModelsAddPage());
  }
}
