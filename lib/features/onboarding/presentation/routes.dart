import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/onboarding/presentation/pages/onboarding.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<OnboardingRoute>(path: '/onboarding')
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(key: state.pageKey, child: const OnboardingPage());
  }
}
