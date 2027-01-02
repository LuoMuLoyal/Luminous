import 'dart:convert';

import 'package:crypto/crypto.dart';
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
    PluginDirectoryItem directory, {
    Map<String, String> assets = const <String, String>{},
  }) async {
    final status = _validate(directory, assets);
    if (status != null) return status;

    final existingIndex = state.indexWhere(
      (record) => record.directory.id == directory.id,
    );
    final previous = existingIndex >= 0 ? state[existingIndex] : null;
    final record = ExternalPluginRecord(
      directory: directory,
      enabled: previous?.enabled ?? true,
      revision: (previous?.revision ?? 0) + 1,
      assets: Map<String, String>.unmodifiable(assets),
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

  ExternalPluginInstallStatus? _validate(
    PluginDirectoryItem directory,
    Map<String, String> assets,
  ) {
    if (BundledPluginCatalog.items.any((item) => item.id == directory.id)) {
      return ExternalPluginInstallStatus.reservedId;
    }
    if (!_pluginIdPattern.hasMatch(directory.id) ||
        !directory.removable ||
        directory.kind != PluginKind.declarative) {
      return ExternalPluginInstallStatus.invalid;
    }
    final contributions = directory.contributions;
    if (contributions.layoutTemplates.isNotEmpty ||
        contributions.skills.isNotEmpty ||
        contributions.connectors.isNotEmpty) {
      return ExternalPluginInstallStatus.invalid;
    }
    for (final asset in contributions.assets) {
      final content = assets[asset.path];
      if (content == null || !_isSafeRelativePath(asset.path)) {
        return ExternalPluginInstallStatus.invalid;
      }
      final expected = asset.sha256?.trim().toLowerCase();
      if (expected != null && expected.isNotEmpty) {
        final actual = sha256.convert(utf8.encode(content)).toString();
        if (actual != expected) return ExternalPluginInstallStatus.invalid;
      }
    }
    for (final component in contributions.components) {
      final entry = component.render?['entry'];
      if (entry is String && entry.isNotEmpty && !assets.containsKey(entry)) {
        return ExternalPluginInstallStatus.invalid;
      }
    }
    if (pluginContributionPermissionViolations(
      contributions: contributions,
      permissions: directory.permissions,
    ).isNotEmpty) {
      return ExternalPluginInstallStatus.invalid;
    }
    return null;
  }

  bool _isSafeRelativePath(String path) {
    final backslash = String.fromCharCode(0x5c);
    if (path.isEmpty || path.startsWith('/') || path.contains(backslash)) {
      return false;
    }
    return path.split('/').every((part) => part.isNotEmpty && part != '..');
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
