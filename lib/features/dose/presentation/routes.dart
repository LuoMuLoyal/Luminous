import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/dose/presentation/pages/confirm.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<MedicineDoseConfirmRoute>(path: '/medicine/dose-confirm')
class MedicineDoseConfirmRoute extends GoRouteData
    with $MedicineDoseConfirmRoute {
  const MedicineDoseConfirmRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final query = state.uri.queryParameters;
    return slidePage(
      key: state.pageKey,
      child: MedicineDoseConfirmPage(
        reminderId: query['reminderId'] ?? '',
        date: query['date'] ?? '',
        time: query['time'] ?? '',
        currentMedicineId: query['currentMedicineId'] ?? '',
        notificationId: int.tryParse(query['notificationId'] ?? ''),
      ),
    );
  }
}
