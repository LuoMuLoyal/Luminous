import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_permissions.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';

/// Outcome of installing an external declarative plugin package.
enum ExternalPluginInstallStatus { installed, updated, reservedId, invalid }

final _pluginIdPattern = RegExp(r'^[a-z][a-z0-9_-]*\.[a-z][a-z0-9_-]*$');

/// Local lifecycle for external declarative plugins: install, enable/disable,
/// uninstall, and persistence. Official plugins keep their Lucent install rows.
class ExternalPluginsController extends Notifier<List<ExternalPluginRecord>> {
  ExternalPluginStore get _store => ref.read(externalPluginStoreProvider);

  @override
  List<ExternalPluginRecord> build() => _store.load();

  bool contains(String pluginId) =>
      state.any((record) => record.directory.id == pluginId);

  Future<ExternalPluginInstallStatus> install(
    PluginDirectoryItem directory,
  ) async {
    final status = _validate(directory);
    if (status != null) return status;

    final existingIndex = state.indexWhere(
      (record) => record.directory.id == directory.id,
    );
    final previous = existingIndex >= 0 ? state[existingIndex] : null;
    final record = ExternalPluginRecord(
      directory: directory,
      enabled: previous?.enabled ?? true,
      revision: (previous?.revision ?? 0) + 1,
      installedAt: previous?.installedAt ?? DateTime.now().toUtc(),
    );
    final next = List<ExternalPluginRecord>.of(state);
    if (existingIndex >= 0) {
      next[existingIndex] = record;
    } else {
      next.add(record);
    }
    await _persist(next);
    return previous == null
        ? ExternalPluginInstallStatus.installed
        : ExternalPluginInstallStatus.updated;
  }

  Future<bool> setEnabled(String pluginId, bool enabled) async {
    final index = state.indexWhere((record) => record.directory.id == pluginId);
    if (index < 0) return false;
    final current = state[index];
    if (current.enabled == enabled) return true;
    final next = List<ExternalPluginRecord>.of(state);
    next[index] = current.copyWith(enabled: enabled);
    await _persist(next);
    return true;
  }

  Future<bool> uninstall(String pluginId) async {
    final index = state.indexWhere((record) => record.directory.id == pluginId);
    if (index < 0) return false;
    if (!state[index].directory.removable) return false;
    final next = List<ExternalPluginRecord>.of(state)..removeAt(index);
    await _persist(next);
    return true;
  }

  ExternalPluginInstallStatus? _validate(PluginDirectoryItem directory) {
    if (BundledPluginCatalog.items.any((item) => item.id == directory.id)) {
      return ExternalPluginInstallStatus.reservedId;
    }
    if (!_pluginIdPattern.hasMatch(directory.id) ||
        !directory.removable ||
        directory.kind != PluginKind.declarative) {
      return ExternalPluginInstallStatus.invalid;
    }
    final contributions = directory.contributions;
    if (contributions.assets.isNotEmpty ||
        contributions.layoutTemplates.isNotEmpty ||
        contributions.skills.isNotEmpty ||
        contributions.connectors.isNotEmpty) {
      return ExternalPluginInstallStatus.invalid;
    }
    if (pluginContributionPermissionViolations(
      contributions: contributions,
      permissions: directory.permissions,
    ).isNotEmpty) {
      return ExternalPluginInstallStatus.invalid;
    }
    return null;
  }

  Future<void> _persist(List<ExternalPluginRecord> next) async {
    await _store.save(next);
    state = List<ExternalPluginRecord>.unmodifiable(next);
  }
}

final externalPluginsProvider =
    NotifierProvider<ExternalPluginsController, List<ExternalPluginRecord>>(
      ExternalPluginsController.new,
    );
