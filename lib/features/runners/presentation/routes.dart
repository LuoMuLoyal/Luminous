import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/runners/presentation/pages/detail.dart';
import 'package:luminous/features/runners/presentation/pages/files.dart';
import 'package:luminous/features/runners/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsRunnersRoute>(
  path: '/settings/ai/runners',
  routes: [
    TypedGoRoute<SettingsRunnerDetailRoute>(
      path: ':id',
      routes: [TypedGoRoute<SettingsRunnerFilesRoute>(path: 'files')],
    ),
  ],
)
class SettingsRunnersRoute extends GoRouteData with $SettingsRunnersRoute {
  const SettingsRunnersRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const RunnersSettingsPage());
  }
}

class SettingsRunnerDetailRoute extends GoRouteData
    with $SettingsRunnerDetailRoute {
  const SettingsRunnerDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: RunnerDetailPage(id: id),
    );
  }
}

class SettingsRunnerFilesRoute extends GoRouteData
    with $SettingsRunnerFilesRoute {
  const SettingsRunnerFilesRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: RunnerFilesPage(id: id),
    );
  }
}
