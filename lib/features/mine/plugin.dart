import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/mine/presentation/pages/page.dart';
import 'package:luminous/features/mine/presentation/routes.dart' as mine_routes;
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;

/// Builtin host plugin module for the Mine feature.
class MineHostPlugin extends HostPluginModule {
  const MineHostPlugin();

  @override
  String get id => OfficialPluginIds.mineCore;

  @override
  void activate(PluginContext context) {
    context
      ..registerTabPage('mine', (_) => const MinePage())
      ..registerRoutes(mine_routes.$appRoutes);
  }
}

const mineHostPlugin = MineHostPlugin();
