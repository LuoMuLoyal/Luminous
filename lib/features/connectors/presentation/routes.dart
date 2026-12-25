import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/connectors/presentation/pages/detail.dart';
import 'package:luminous/features/connectors/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsConnectorsRoute>(
  path: '/settings/ai/connectors',
  routes: [TypedGoRoute<SettingsConnectorDetailRoute>(path: ':id')],
)
class SettingsConnectorsRoute extends GoRouteData
    with $SettingsConnectorsRoute {
  const SettingsConnectorsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ConnectorsSettingsPage());
  }
}

class SettingsConnectorDetailRoute extends GoRouteData
    with $SettingsConnectorDetailRoute {
  const SettingsConnectorDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: ConnectorDetailPage(id: id),
    );
  }
}
