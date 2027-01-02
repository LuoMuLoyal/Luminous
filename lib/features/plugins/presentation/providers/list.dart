import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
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
    OfficialPluginIds.todayCore => true,
    OfficialPluginIds.recordCore => true,
    OfficialPluginIds.medicineCore => true,
    OfficialPluginIds.reviewCore => true,
    OfficialPluginIds.mineCore => true,
    _ => false,
  };
}

@riverpod
PluginsLocalCatalog pluginsLocalCatalog(Ref ref) => PluginsLocalCatalog();

@riverpod
Future<List<PluginListEntry>> pluginsList(Ref ref) async {
  final packageInfo = await ref.watch(packageInfoProvider.future);
  final repository = ref.watch(pluginsRepositoryProvider);
  final localCatalog = ref.watch(pluginsLocalCatalogProvider);

  List<PluginDirectoryItem> localItems;
  try {
    localItems = await localCatalog.loadCompatible(
      appVersion: packageInfo.version,
    );
  } catch (_) {
    localItems = const [];
  }
  final localContributions = {
    for (final item in localItems) item.id: item.contributions,
  };

  final directoryEither = await repository
      .listDirectory(appVersion: packageInfo.version)
      .run();
  final directory = directoryEither.fold(
    (_) => localItems,
    (items) => [
      for (final item in items)
        item.withContributions(
          localContributions[item.id] ?? item.contributions,
        ),
    ],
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
