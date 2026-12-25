import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/skills/presentation/pages/detail.dart';
import 'package:luminous/features/skills/presentation/pages/list.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<SettingsSkillsRoute>(
  path: '/settings/ai/skills',
  routes: [TypedGoRoute<SettingsSkillDetailRoute>(path: ':id')],
)
class SettingsSkillsRoute extends GoRouteData with $SettingsSkillsRoute {
  const SettingsSkillsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const SkillsSettingsPage());
  }
}

class SettingsSkillDetailRoute extends GoRouteData
    with $SettingsSkillDetailRoute {
  const SettingsSkillDetailRoute({required this.id});

  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: SkillDetailPage(id: id),
    );
  }
}
