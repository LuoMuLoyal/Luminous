import 'package:luminous/core/composition/plugin_defaults.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_dependencies.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/externals.dart';
import 'package:luminous/features/settings/presentation/providers/package_info.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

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
  final composition = ref.watch(pluginCompositionProvider);
  final externals = ref.watch(externalPluginsProvider);
  final externalById = {
    for (final record in externals) record.directory.id: record,
  };
  final officialIds = {for (final item in directory) item.id};
  final merged = [
    ...directory,
    for (final record in externals)
      if (!officialIds.contains(record.directory.id)) record.directory,
  ];
  return resolvePluginDependencies([
    for (final item in merged)
      PluginListEntry(
        directory: item,
        install: byId[item.id],
        enabled: externalById.containsKey(item.id)
            ? externalById[item.id]!.enabled
            : byId[item.id]?.enabled ??
                  composition.enabledByPlugin[item.id] ??
                  false,
      ),
  ]);
}

/// Resolved enable flag for host gates (registry / OCR). Falls back to
/// builtin defaults while loading or if the Lucent call fails.
@riverpod
bool pluginEnabled(Ref ref, String pluginId) {
  final fallback = ref.watch(pluginDefaultEnabledProvider);
  final asyncList = ref.watch(pluginsListProvider);
  return asyncList.when(
    data: (entries) {
      for (final entry in entries) {
        if (entry.directory.id == pluginId) return entry.enabled;
      }
      return fallback(pluginId);
    },
    loading: () => fallback(pluginId),
    error: (_, _) => fallback(pluginId),
  );
}
