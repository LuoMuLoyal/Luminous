import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_capabilities.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/domain/services/plugin_permissions.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';

/// Outcome of installing an external plugin package.
enum ExternalPluginInstallStatus {
  installed,
  updated,
  reservedId,
  invalid,
  signatureInvalid,
  untrustedKey,
  executableUnavailable,
}

final _pluginIdPattern = RegExp(r'^[a-z][a-z0-9_-]*\.[a-z][a-z0-9_-]*$');

/// Local lifecycle for external plugins: install, enable/disable, executable
/// activation, uninstall, and persistence. Official plugins keep their Lucent
/// install rows.
class ExternalPluginsController extends Notifier<List<ExternalPluginRecord>> {
  ExternalPluginStore get _store => ref.read(externalPluginStoreProvider);

  final Map<String, ExecutablePluginSession> _sessions =
      <String, ExecutablePluginSession>{};
  bool _disposed = false;

  @override
  List<ExternalPluginRecord> build() {
    _disposed = false;
    _sessions.clear();
    ref.onDispose(() {
      _disposed = true;
      for (final session in _sessions.values) {
        unawaited(session.close());
      }
      _sessions.clear();
    });
    final records = _store.load();
    if (records.any((record) => record.enabled && record.executable != null)) {
      unawaited(
        Future<void>.microtask(() async {
          if (_disposed) return;
          await restoreExecutableSessions();
        }),
      );
    }
    return records;
  }

  bool contains(String pluginId) =>
      state.any((record) => record.directory.id == pluginId);

  /// Active isolated runtime for an enabled executable plugin, if any.
  ExecutablePluginSession? sessionOf(String pluginId) => _sessions[pluginId];

  bool hasExecutableSession(String pluginId) => _sessions.containsKey(pluginId);

  Future<ExternalPluginInstallStatus> installPackage(
    ExternalPluginPackage package,
  ) {
    return install(
      package.directory,
      assets: package.assets,
      executable: package.executable,
    );
  }

  Future<ExternalPluginInstallStatus> install(
    PluginDirectoryItem directory, {
    Map<String, String> assets = const <String, String>{},
    ExternalPluginExecutable? executable,
  }) async {
    final status = await _validate(directory, assets, executable);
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
      executable: executable,
      installedAt: previous?.installedAt ?? DateTime.now().toUtc(),
    );
    final next = List<ExternalPluginRecord>.of(state);
    if (existingIndex >= 0) {
      next[existingIndex] = record;
    } else {
      next.add(record);
    }

    ExecutablePluginSession? nextSession;
    if (record.enabled && executable != null) {
      nextSession = await _openExecutableSession(record);
      if (nextSession == null) {
        return ExternalPluginInstallStatus.executableUnavailable;
      }
    }
    final previousSession = _sessions.remove(directory.id);
    try {
      await _persist(next);
    } on Object {
      await nextSession?.close();
      rethrow;
    }
    await previousSession?.close();
    if (nextSession != null) _sessions[directory.id] = nextSession;
    return previous == null
        ? ExternalPluginInstallStatus.installed
        : ExternalPluginInstallStatus.updated;
  }

  Future<bool> setEnabled(String pluginId, bool enabled) async {
    final index = state.indexWhere((record) => record.directory.id == pluginId);
    if (index < 0) return false;
    final current = state[index];
    if (current.enabled == enabled) {
      if (enabled &&
          current.executable != null &&
          !_sessions.containsKey(pluginId)) {
        if (!await _isExecutableSignatureValid(current)) return false;
        final session = await _openExecutableSession(current);
        if (session == null) return false;
        _sessions[pluginId] = session;
      }
      return true;
    }

    ExecutablePluginSession? nextSession;
    if (enabled && current.executable != null) {
      if (!await _isExecutableSignatureValid(current)) return false;
      nextSession = await _openExecutableSession(current);
      if (nextSession == null) return false;
    }

    final next = List<ExternalPluginRecord>.of(state);
    next[index] = current.copyWith(enabled: enabled);
    try {
      await _persist(next);
    } on Object {
      await nextSession?.close();
      rethrow;
    }
    if (enabled && nextSession != null) {
      final previousSession = _sessions.remove(pluginId);
      await previousSession?.close();
      _sessions[pluginId] = nextSession;
    } else if (!enabled) {
      final session = _sessions.remove(pluginId);
      await session?.close();
    }
    return true;
  }

  Future<bool> uninstall(String pluginId) async {
    final index = state.indexWhere((record) => record.directory.id == pluginId);
    if (index < 0) return false;
    if (!state[index].directory.removable) return false;
    final next = List<ExternalPluginRecord>.of(state)..removeAt(index);
    await _persist(next);
    final session = _sessions.remove(pluginId);
    await session?.close();
    return true;
  }

  /// Invokes a JSON-exported function on an enabled executable plugin.
  Future<String?> invokeExecutable(
    String pluginId,
    String functionName,
    String inputJson,
  ) async {
    final record = state
        .where((item) => item.directory.id == pluginId)
        .firstOrNull;
    if (record == null || !record.enabled || record.executable == null) {
      return null;
    }
    var session = _sessions[pluginId];
    if (session == null) {
      if (!await _isExecutableSignatureValid(record)) return null;
      session = await _openExecutableSession(record);
      if (session == null) return null;
      _sessions[pluginId] = session;
    }
    return session.invoke(functionName, inputJson);
  }

  /// Re-activates persisted enabled executable plugins after app start.
  Future<int> restoreExecutableSessions() async {
    var activated = 0;
    var changed = false;
    final next = List<ExternalPluginRecord>.of(state);
    for (var i = 0; i < next.length; i++) {
      final record = next[i];
      if (!record.enabled || record.executable == null) continue;
      if (_sessions.containsKey(record.directory.id)) continue;
      if (!await _isExecutableSignatureValid(record)) {
        next[i] = record.copyWith(enabled: false);
        changed = true;
        continue;
      }
      final session = await _openExecutableSession(record);
      if (session == null) {
        next[i] = record.copyWith(enabled: false);
        changed = true;
        continue;
      }
      _sessions[record.directory.id] = session;
      activated++;
    }
    if (changed && !_disposed) {
      await _persist(next);
    }
    return activated;
  }

  Future<ExternalPluginInstallStatus?> _validate(
    PluginDirectoryItem directory,
    Map<String, String> assets,
    ExternalPluginExecutable? executable,
  ) async {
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
    if (executable != null) {
      if (pluginExecutablePermissionViolations(
        runtime: executable.runtime,
        permissions: directory.permissions,
      ).isNotEmpty) {
        return ExternalPluginInstallStatus.invalid;
      }
      final verification = await ref
          .read(pluginSignatureVerifierProvider)
          .verify(directory: directory, assets: assets, executable: executable);
      switch (verification) {
        case PluginSignatureVerification.valid:
          break;
        case PluginSignatureVerification.untrustedKey:
          return ExternalPluginInstallStatus.untrustedKey;
        case PluginSignatureVerification.unsupportedAlgorithm:
        case PluginSignatureVerification.invalidSignature:
          return ExternalPluginInstallStatus.signatureInvalid;
      }
    }
    return null;
  }

  Future<bool> _isExecutableSignatureValid(ExternalPluginRecord record) async {
    final executable = record.executable;
    if (executable == null) return true;
    final verification = await ref
        .read(pluginSignatureVerifierProvider)
        .verify(
          directory: record.directory,
          assets: record.assets,
          executable: executable,
        );
    return verification == PluginSignatureVerification.valid;
  }

  Future<ExecutablePluginSession?> _openExecutableSession(
    ExternalPluginRecord record,
  ) async {
    final executable = record.executable;
    if (executable == null) return null;
    try {
      final hostCapabilities = <String, ExecutablePluginCapabilityHandler>{
        for (final capability in ref.read(pluginHostCapabilitiesProvider))
          if (capability.isGrantedBy(record.directory.permissions))
            capability.id: capability.handler,
      };
      final result = await ref
          .read(pluginExecutableLoaderProvider)
          .load(
            ExecutablePluginPackageRequest(
              pluginId: record.directory.id,
              runtime: executable.runtime,
              moduleBytes: executablePluginSourceBytes(executable.source),
              entrypoint: executable.entrypoint,
              hostCapabilities: hostCapabilities,
            ),
          );
      return switch (result) {
        ExecutablePluginLoadAccepted(:final session) => session,
        ExecutablePluginLoadRejected() => null,
      };
    } on Object {
      return null;
    }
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
