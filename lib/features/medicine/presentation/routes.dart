import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/medicine/presentation/pages/detail.dart';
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
