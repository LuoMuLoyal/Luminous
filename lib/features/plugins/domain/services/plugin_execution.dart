import 'dart:convert';
import 'dart:typed_data';

import 'package:luminous/features/plugins/domain/services/plugin_capabilities.dart';

/// Runtime family that an isolated executable plugin runs inside.
enum ExecutablePluginRuntime { wasm, javascript }

/// Request handed to an [ExecutablePluginLoader] when the host attempts to
/// load a third-party executable plugin package.
class ExecutablePluginPackageRequest {
  const ExecutablePluginPackageRequest({
    required this.pluginId,
    required this.runtime,
    required this.moduleBytes,
    this.entrypoint = 'activate',
    this.hostCapabilities = const <String, ExecutablePluginCapabilityHandler>{},
  });

  final String pluginId;
  final ExecutablePluginRuntime runtime;
  final Uint8List moduleBytes;
  final String entrypoint;

  /// Capabilities explicitly granted to this plugin, keyed by capability id.
  final Map<String, ExecutablePluginCapabilityHandler> hostCapabilities;
}

/// Active isolated instance of an executable plugin.
///
/// All calls cross a string/JSON boundary; the plugin never receives Dart
/// object references or unrestricted host callbacks.
abstract interface class ExecutablePluginSession {
  String get pluginId;

  /// Invokes a function exported on `globalThis.lumenPlugin` with a JSON
  /// input string and returns the JSON result string.
  Future<String> invoke(String functionName, String inputJson);

  Future<void> close();
}

/// Result of an executable plugin load attempt.
sealed class ExecutablePluginLoadResult {
  const ExecutablePluginLoadResult();
}

final class ExecutablePluginLoadAccepted extends ExecutablePluginLoadResult {
  const ExecutablePluginLoadAccepted(this.session);

  final ExecutablePluginSession session;
}

final class ExecutablePluginLoadRejected extends ExecutablePluginLoadResult {
  const ExecutablePluginLoadRejected(this.reason);

  final String reason;
}

/// Boundary for loading third-party executable plugin code.
///
/// Implementations must execute plugin code only inside an isolation boundary
/// with explicit resource budgets and a JSON-only capability surface. The
/// host never hands Dart closures or platform objects directly to the runtime.
abstract interface class ExecutablePluginLoader {
  Future<ExecutablePluginLoadResult> load(
    ExecutablePluginPackageRequest request,
  );
}

/// Fail-closed loader used when no isolated runtime is available.
///
/// It never executes bytes supplied by a package; it returns a deterministic
/// rejection so callers can surface an actionable error and keep the host
/// process unchanged.
final class FailClosedExecutablePluginLoader implements ExecutablePluginLoader {
  const FailClosedExecutablePluginLoader({this.reason = rejectionReason});

  static const String rejectionReason =
      'Executable plugins are disabled: this host build has no isolated '
      'executable plugin runtime configured.';

  final String reason;

  @override
  Future<ExecutablePluginLoadResult> load(
    ExecutablePluginPackageRequest request,
  ) async {
    return ExecutablePluginLoadRejected(reason);
  }
}

/// Encodes JavaScript plugin source as UTF-8 bytes for loader requests.
Uint8List executablePluginSourceBytes(String source) =>
    Uint8List.fromList(utf8.encode(source));
