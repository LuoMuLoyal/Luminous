import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/channels/presentation/pages/detail.dart';
import 'package:luminous/features/channels/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsChannelsRoute>(
  path: '/settings/ai/channels',
  routes: [TypedGoRoute<SettingsChannelDetailRoute>(path: ':id')],
)
class SettingsChannelsRoute extends GoRouteData with $SettingsChannelsRoute {
  const SettingsChannelsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ChannelsSettingsPage());
  }
}

class SettingsChannelDetailRoute extends GoRouteData
    with $SettingsChannelDetailRoute {
  const SettingsChannelDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: ChannelDetailPage(id: id),
    );
  }
}
