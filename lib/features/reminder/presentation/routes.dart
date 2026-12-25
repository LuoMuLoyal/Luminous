import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/reminder/presentation/pages/detail.dart';
import 'package:luminous/features/reminder/presentation/pages/edit.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<MedicineRemindersNewRoute>(path: '/medicine/reminders/new')
class MedicineRemindersNewRoute extends GoRouteData
    with $MedicineRemindersNewRoute {
  const MedicineRemindersNewRoute({this.medicineId});

  final String? medicineId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
    return sidePanelPage(
      key: state.pageKey,
      isDesktop: isDesktop,
      child: MedicineReminderEditPage(initialMedicineId: medicineId),
    );
  }
}

@TypedGoRoute<MedicineReminderDetailRoute>(
  path: '/medicine/reminders/:medicineId',
)
class MedicineReminderDetailRoute extends GoRouteData
    with $MedicineReminderDetailRoute {
  const MedicineReminderDetailRoute({required this.medicineId});

  final String medicineId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
    return sidePanelPage(
      key: state.pageKey,
      isDesktop: isDesktop,
      child: MedicineReminderDetailPage(currentMedicineId: medicineId),
    );
  }
}

@TypedGoRoute<MedicineReminderEditRoute>(
  path: '/medicine/reminders/:medicineId/edit',
)
class MedicineReminderEditRoute extends GoRouteData
    with $MedicineReminderEditRoute {
  const MedicineReminderEditRoute({required this.medicineId});

  final String medicineId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
    return sidePanelPage(
      key: state.pageKey,
      isDesktop: isDesktop,
      child: MedicineReminderEditPage(currentMedicineId: medicineId),
    );
  }
}
