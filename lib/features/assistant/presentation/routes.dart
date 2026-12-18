import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/assistant/presentation/pages/page.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<AssistantRoute>(path: '/assistant')
class AssistantRoute extends GoRouteData with $AssistantRoute {
  const AssistantRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final prompt = state.uri.queryParameters['prompt']?.trim();
    return slidePage(
      key: state.pageKey,
      child: AssistantPage(
        initialPrompt: prompt == null || prompt.isEmpty ? null : prompt,
      ),
    );
  }
}
