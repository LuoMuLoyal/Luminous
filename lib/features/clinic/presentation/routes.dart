import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/clinic/presentation/pages/shared.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<ClinicSharedRoute>(path: '/review/clinic-summary/:token')
class ClinicSharedRoute extends GoRouteData with $ClinicSharedRoute {
  const ClinicSharedRoute({required this.token});

  final String token;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    if (token.isEmpty) {
      return slidePage(
        key: state.pageKey,
        child: Scaffold(
          body: Center(child: Text(context.l10n.commonInvalidLinkMissingToken)),
        ),
      );
    }
    return slidePage(
      key: state.pageKey,
      child: ClinicSummarySharedPage(token: token),
    );
  }
}
