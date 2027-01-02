import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;
import 'package:luminous/features/record/presentation/pages/page.dart';
import 'package:luminous/features/record/presentation/routes.dart'
    as record_routes;

/// Builtin host plugin module for the Record feature.
class RecordHostPlugin extends HostPluginModule {
  const RecordHostPlugin();

  @override
  String get id => OfficialPluginIds.recordCore;

  @override
  void activate(PluginContext context) {
    context
      ..registerTabPage('record', (_) => const RecordPage())
      ..registerRoutes(record_routes.$appRoutes);
  }
}

const recordHostPlugin = RecordHostPlugin();
