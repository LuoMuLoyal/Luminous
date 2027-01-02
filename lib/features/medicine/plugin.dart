import 'package:luminous/core/plugins/context.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/medicine/presentation/pages/page.dart';
import 'package:luminous/features/medicine/presentation/routes.dart'
    as medicine_routes;
import 'package:luminous/features/plugins/domain/entities/plugin.dart'
    show OfficialPluginIds;

/// Builtin host plugin module for the Medicine feature.
class MedicineHostPlugin extends HostPluginModule {
  const MedicineHostPlugin();

  @override
  String get id => OfficialPluginIds.medicineCore;

  @override
  void activate(PluginContext context) {
    context
      ..registerTabPage('medicine', (_) => const MedicinePage())
      ..registerRoutes(medicine_routes.$appRoutes);
  }
}

const medicineHostPlugin = MedicineHostPlugin();
