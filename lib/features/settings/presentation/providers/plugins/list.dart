import 'package:luminous/features/settings/domain/entities/plugin.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/package_info.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

bool builtinPluginDefaultEnabled(String pluginId) {
  return switch (pluginId) {
    OfficialPluginIds.ocr => true,
    OfficialPluginIds.safetyTip => false,
    OfficialPluginIds.healthKit => false,
    OfficialPluginIds.mealKit => false,
    OfficialPluginIds.workoutKit => false,
    OfficialPluginIds.labsKit => false,
    OfficialPluginIds.medsKit => false,
    OfficialPluginIds.cycleKit => false,
    _ => false,
  };
}

@riverpod
PluginsLocalCatalog pluginsLocalCatalog(Ref ref) => PluginsLocalCatalog();

@riverpod
Future<List<PluginListEntry>> pluginsList(Ref ref) async {
  final packageInfo = await ref.watch(packageInfoProvider.future);
  final repository = ref.watch(pluginsRepositoryProvider);

  final directoryEither = await repository
      .listDirectory(appVersion: packageInfo.version)
      .run();
  final directory = await directoryEither.fold(
    (_) => ref
        .watch(pluginsLocalCatalogProvider)
        .loadCompatible(appVersion: packageInfo.version),
    (items) async => items,
  );

  final installsEither = await repository.listInstalls().run();
  final installs = installsEither.fold(
    (_) => const <PluginInstallState>[],
    (items) => items,
  );
  final byId = {for (final install in installs) install.pluginId: install};
  return [
    for (final item in directory)
      PluginListEntry(
        directory: item,
        install: byId[item.id],
        enabled: byId[item.id]?.enabled ?? item.defaultEnabled,
      ),
  ];
}

/// Resolved enable flag for host gates (registry / OCR). Falls back to
/// builtin defaults while loading or if the Lucent call fails.
@riverpod
bool pluginEnabled(Ref ref, String pluginId) {
  final asyncList = ref.watch(pluginsListProvider);
  return asyncList.when(
    data: (entries) {
      for (final entry in entries) {
        if (entry.directory.id == pluginId) return entry.enabled;
      }
      return builtinPluginDefaultEnabled(pluginId);
    },
    loading: () => builtinPluginDefaultEnabled(pluginId),
    error: (_, _) => builtinPluginDefaultEnabled(pluginId),
  );
}
