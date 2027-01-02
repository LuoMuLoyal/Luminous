import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/today/presentation/pages/page.dart';

/// Builtin host plugin module for the Today feature.
class TodayHostPlugin extends HostPluginModule {
  const TodayHostPlugin();

  @override
  String get id => OfficialPluginIds.todayCore;

  @override
  void activate(PluginContext context) {
    context.registerTabPage('today', (_) => const TodayPage());
  }
}

const todayHostPlugin = TodayHostPlugin();
