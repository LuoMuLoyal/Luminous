import 'package:go_router/go_router.dart';
import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/auth/presentation/routes.dart' as auth_routes;
import 'package:luminous/features/channels/presentation/routes.dart'
    as channels_routes;
import 'package:luminous/features/clinic/presentation/routes.dart'
    as clinic_routes;
import 'package:luminous/features/connectors/presentation/routes.dart'
    as connectors_routes;
import 'package:luminous/features/customizer/presentation/routes.dart'
    as customizer_routes;
import 'package:luminous/features/dose/presentation/routes.dart' as dose_routes;
import 'package:luminous/features/health_data/presentation/routes.dart'
    as health_data_routes;
import 'package:luminous/features/legal/presentation/routes.dart'
    as legal_routes;
import 'package:luminous/features/medicine/plugin.dart';
import 'package:luminous/features/models/presentation/routes.dart'
    as models_routes;
import 'package:luminous/features/notification/presentation/routes.dart'
    as notification_routes;
import 'package:luminous/features/onboarding/presentation/routes.dart'
    as onboarding_routes;
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/plugins/presentation/routes.dart'
    as plugins_routes;
import 'package:luminous/features/reminder/presentation/routes.dart'
    as reminder_routes;
import 'package:luminous/features/runners/presentation/routes.dart'
    as runners_routes;
import 'package:luminous/features/safety/presentation/routes.dart'
    as safety_routes;
import 'package:luminous/features/scan/presentation/routes.dart' as scan_routes;
import 'package:luminous/features/search/presentation/providers/search_routes.dart'
    as search_routes;
import 'package:luminous/features/settings/presentation/routes.dart'
    as settings_routes;
import 'package:luminous/features/shell/presentation/routes.dart'
    as shell_routes;
import 'package:luminous/features/skills/presentation/routes.dart'
    as skills_routes;

CallbackHostPluginModule _routePlugin(
  String id,
  List<RouteBase> routes, {
  List<String> dependsOn = const <String>[],
}) {
  return CallbackHostPluginModule(
    id: id,
    dependsOn: dependsOn,
    onActivate: (context) => context.registerRoutes(routes),
  );
}

/// Route-only builtin host plugins. Order is significant where static routes
/// must win over parameterized routes (e.g. `/customize/nav` before
/// `/customize/:surface`).
final List<HostPluginModule> builtinRouteHostPluginModules = <HostPluginModule>[
  CallbackHostPluginModule(
    id: OfficialPluginIds.medicineCore,
    onActivate: (context) {
      medicineHostPlugin.activate(context);
      context.registerRoutes([
        ...reminder_routes.$appRoutes,
        ...dose_routes.$appRoutes,
        ...scan_routes.$appRoutes,
      ]);
    },
  ),
  _routePlugin(
    OfficialPluginIds.authCore,
    auth_routes.$appRoutes,
    dependsOn: const [OfficialPluginIds.storageCore],
  ),
  _routePlugin(OfficialPluginIds.onboardingCore, onboarding_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.safetyCore, safety_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.shellCore, shell_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.customizerCore, customizer_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.settingsCore, settings_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.connectorsCore, connectors_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.skillsCore, skills_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.pluginsCore, plugins_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.runnersCore, runners_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.channelsCore, channels_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.modelsCore, models_routes.$appRoutes),
  _routePlugin(
    OfficialPluginIds.notificationCore,
    notification_routes.$appRoutes,
  ),
  _routePlugin(OfficialPluginIds.legalCore, legal_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.clinicCore, clinic_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.searchCore, search_routes.$appRoutes),
  _routePlugin(OfficialPluginIds.healthDataCore, health_data_routes.$appRoutes),
];
