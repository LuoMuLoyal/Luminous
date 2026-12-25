import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/safety/presentation/pages/check.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<MedicineRiskCheckRoute>(path: '/medicine/risk-check')
class MedicineRiskCheckRoute extends GoRouteData with $MedicineRiskCheckRoute {
  const MedicineRiskCheckRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const MedicineRiskCheckPage());
  }
}
