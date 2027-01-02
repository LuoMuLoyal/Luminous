import 'package:luminous/app/composition/plugins/route_hosts.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/assistant/plugin.dart';
import 'package:luminous/features/mine/plugin.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/record/plugin.dart';
import 'package:luminous/features/review/plugin.dart';
import 'package:luminous/features/scan/plugin.dart';
import 'package:luminous/features/today/plugin.dart';

/// Builtin host modules packaged as official plugins.
///
/// The kernel activates these only while their manifest plugin is enabled.
final List<HostPluginModule> builtinHostPluginModules = <HostPluginModule>[
  CallbackHostPluginModule(
    id: OfficialPluginIds.storageCore,
    onActivate: (_) {},
  ),
  CallbackHostPluginModule(
    id: OfficialPluginIds.syncCore,
    dependsOn: const [OfficialPluginIds.storageCore],
    onActivate: (_) {},
  ),
  CallbackHostPluginModule(
    id: OfficialPluginIds.safetyCore,
    onActivate: (_) {},
  ),
  CallbackHostPluginModule(
    id: OfficialPluginIds.networkCore,
    dependsOn: const [OfficialPluginIds.authCore],
    onActivate: (_) {},
  ),
  CallbackHostPluginModule(
    id: OfficialPluginIds.analyticsCore,
    dependsOn: const [OfficialPluginIds.syncCore],
    onActivate: (_) {},
  ),
  todayHostPlugin,
  recordHostPlugin,
  reviewHostPlugin,
  mineHostPlugin,
  assistantHostPlugin,
  ocrHostPlugin,
  ...builtinRouteHostPluginModules,
];
