import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/medicine/presentation/pages/detail.dart';
import 'package:luminous/features/medicine/presentation/pages/dose_confirm.dart';
import 'package:luminous/features/medicine/presentation/pages/reminder/detail.dart';
import 'package:luminous/features/medicine/presentation/pages/reminder/edit.dart';
import 'package:luminous/features/medicine/presentation/pages/risk_check.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

@TypedGoRoute<MedicineDetailRoute>(path: '/medicine/detail/:source/:id')
class MedicineDetailRoute extends GoRouteData with $MedicineDetailRoute {
  const MedicineDetailRoute({required this.source, required this.id});

  final String source;
  final String id;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(
      key: state.pageKey,
      child: MedicineDetailPage(source: source, id: id),
    );
  }
}

@TypedGoRoute<MedicineRiskCheckRoute>(path: '/medicine/risk-check')
class MedicineRiskCheckRoute extends GoRouteData with $MedicineRiskCheckRoute {
  const MedicineRiskCheckRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const MedicineRiskCheckPage());
  }
}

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
