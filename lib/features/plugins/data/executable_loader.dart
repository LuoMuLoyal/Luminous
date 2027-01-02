import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:jsf/jsf.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';

/// Minimal low-level script runtime surface consumed by the executable plugin
/// loader. Tests inject a fake implementation; production uses [JsRuntime].
abstract interface class ExecutableScriptRuntime {
  Object? eval(String source, {String filename = '<eval>'});

  Future<Object?> evalAsync(String source, {Duration? timeout});

  void registerFunction(
    String name,
    Object? Function(List<Object?> arguments) callback,
  );

  void dispose();
}

/// Creates a sandboxed script runtime with the supplied resource budgets.
typedef ExecutableScriptRuntimeFactory =
    ExecutableScriptRuntime Function({
      required Duration timeout,
      required int memoryLimitBytes,
      required int maxStackSizeBytes,
      required int maxCallbacks,
      required int maxPendingFutures,
      required int maxModuleSourceBytes,
    });

final class _JsfScriptRuntime implements ExecutableScriptRuntime {
  _JsfScriptRuntime(this._runtime);

  final JsRuntime _runtime;

  @override
  Object? eval(String source, {String filename = '<eval>'}) {
    return _runtime.eval(source, filename: filename);
  }

  @override
  Future<Object?> evalAsync(String source, {Duration? timeout}) async {
    return _runtime.evalAsync(source, filename: '<plugin>', timeout: timeout);
  }

  @override
  void registerFunction(
    String name,
    Object? Function(List<Object?> arguments) callback,
  ) {
    _runtime.registerFunction(name, callback);
  }

  @override
  void dispose() => _runtime.dispose();
}

ExecutableScriptRuntime _createJsfRuntime({
  required Duration timeout,
  required int memoryLimitBytes,
  required int maxStackSizeBytes,
  required int maxCallbacks,
  required int maxPendingFutures,
  required int maxModuleSourceBytes,
}) {
  return _JsfScriptRuntime(
    JsRuntime(
      options: JsRuntimeOptions(
        memoryLimitBytes: memoryLimitBytes,
        maxStackSizeBytes: maxStackSizeBytes,
        timeout: timeout,
        maxTimers: 64,
        maxCallbacks: maxCallbacks,
        maxPendingFutures: maxPendingFutures,
        maxModuleSourceBytes: maxModuleSourceBytes,
      ),
    ),
  );
}

const String _hostBridgeBootstrapScript = '''
Object.defineProperty(globalThis, 'lumenHost', {
  value: Object.freeze({
    call(capability, method, payloadJson) {
      if (typeof capability !== 'string' ||
          typeof method !== 'string' ||
          typeof payloadJson !== 'string') {
        return Promise.reject(new Error(
          'lumenHost.call expects string arguments'));
      }
      return Promise.resolve(
        globalThis.__lumenHostCall(capability, method, payloadJson));
    }
  }),
  writable: false,
  configurable: false
});
''';

/// Isolated JavaScript executable plugin loader backed by QuickJS via `jsf`.
///
/// Sandbox guarantees:
/// - one independent runtime per plugin, never shared across plugins;
/// - no fetch, ES modules, or host callbacks are exposed to the plugin;
/// - every call crosses a JSON string boundary;
/// - native builds enforce heap, stack, callback and wall-clock limits;
/// - web builds fail closed because same-origin browser scripts are not a
///   security boundary for untrusted third-party code.
final class JsExecutablePluginLoader implements ExecutablePluginLoader {
  JsExecutablePluginLoader({
    ExecutableScriptRuntimeFactory? runtimeFactory,
    this.web = kIsWeb,
    this.timeout = const Duration(seconds: 2),
    this.memoryLimitBytes = 32 * 1024 * 1024,
    this.maxStackSizeBytes = 512 * 1024,
    this.maxCallbacks = 32,
    this.maxPendingFutures = 16,
    this.maxModuleSourceBytes = 256 * 1024,
    this.maxSourceBytes = 256 * 1024,
  }) : _runtimeFactory = runtimeFactory ?? _createJsfRuntime;

  final ExecutableScriptRuntimeFactory _runtimeFactory;
  final bool web;
  final Duration timeout;
  final int memoryLimitBytes;
  final int maxStackSizeBytes;
  final int maxCallbacks;
  final int maxPendingFutures;
  final int maxModuleSourceBytes;
  final int maxSourceBytes;

  @override
  Future<ExecutablePluginLoadResult> load(
    ExecutablePluginPackageRequest request,
  ) async {
    if (web) {
      return const ExecutablePluginLoadRejected(
        'Executable plugins are disabled on web: browser scripts do not form '
        'an isolation boundary for untrusted code; use declarative plugins.',
      );
    }
    if (request.runtime != ExecutablePluginRuntime.javascript) {
      return const ExecutablePluginLoadRejected(
        'Executable runtime "wasm" is not enabled in this host build; only the '
        'isolated JavaScript runtime is available.',
      );
    }
    if (request.moduleBytes.isEmpty ||
        request.moduleBytes.length > maxSourceBytes) {
      return ExecutablePluginLoadRejected(
        'Executable plugin source must be between 1 and $maxSourceBytes bytes.',
      );
    }
    final String source;
    try {
      source = utf8.decode(request.moduleBytes);
    } on FormatException {
      return const ExecutablePluginLoadRejected(
        'Executable plugin source must be valid UTF-8 JavaScript.',
      );
    }
    if (!_validPluginId.hasMatch(request.pluginId)) {
      return const ExecutablePluginLoadRejected(
        'Executable plugin id is invalid.',
      );
    }

    final ExecutableScriptRuntime runtime;
    try {
      runtime = _runtimeFactory(
        timeout: timeout,
        memoryLimitBytes: memoryLimitBytes,
        maxStackSizeBytes: maxStackSizeBytes,
        maxCallbacks: maxCallbacks,
        maxPendingFutures: maxPendingFutures,
        maxModuleSourceBytes: maxModuleSourceBytes,
      );
    } on Object catch (error) {
      return ExecutablePluginLoadRejected(
        'Unable to start isolated JavaScript runtime: ${_describe(error)}',
      );
    }

    final session = _JsExecutablePluginSession(
      request.pluginId,
      runtime,
      timeout,
    );
    try {
      runtime.registerFunction('__lumenHostCall', (arguments) async {
        if (arguments.length != 3 ||
            arguments[0] is! String ||
            arguments[1] is! String ||
            arguments[2] is! String) {
          throw StateError(
            'lumenHost.call requires (capability, method, payloadJson) strings',
          );
        }
        final capabilityId = arguments[0] as String;
        final method = arguments[1] as String;
        final payloadJson = arguments[2] as String;
        final handler = request.hostCapabilities[capabilityId];
        if (handler == null) {
          throw StateError(
            'Capability "$capabilityId" is not granted to ${request.pluginId}',
          );
        }
        return await handler(request.pluginId, method, payloadJson);
      });
      runtime.eval(_hostBridgeBootstrapScript, filename: '<lumen_host>');
      runtime.eval(source, filename: '${request.pluginId}.js');
      await session.invoke(request.entrypoint, '{}');
      return ExecutablePluginLoadAccepted(session);
    } on Object catch (error) {
      await session.close();
      return ExecutablePluginLoadRejected(
        'Executable plugin failed during load: ${_describe(error)}',
      );
    }
  }

  static final RegExp _validPluginId = RegExp(
    r'^[a-z][a-z0-9_-]*\.[a-z][a-z0-9_-]*$',
  );
}

final class _JsExecutablePluginSession implements ExecutablePluginSession {
  _JsExecutablePluginSession(this.pluginId, this._runtime, this._timeout);

  @override
  final String pluginId;
  final ExecutableScriptRuntime _runtime;
  final Duration _timeout;
  bool _closed = false;

  static final RegExp _validFunction = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

  @override
  Future<String> invoke(String functionName, String inputJson) async {
    if (_closed) {
      throw StateError('Executable plugin session for $pluginId is closed.');
    }
    if (!_validFunction.hasMatch(functionName)) {
      throw ArgumentError.value(
        functionName,
        'functionName',
        'must be a JavaScript identifier',
      );
    }
    final script =
        '(async () => {\n'
        '  const plugin = globalThis.lumenPlugin;\n'
        '  if (plugin == null || typeof plugin[${jsonEncode(functionName)}] '
        '!== "function") {\n'
        '    throw new Error("Executable plugin function is missing");\n'
        '  }\n'
        '  const result = await plugin[${jsonEncode(functionName)}]'
        '(${jsonEncode(inputJson)});\n'
        '  return typeof result === "string" ? result : JSON.stringify('
        'result ?? null);\n'
        '})()';
    final Object? raw;
    try {
      raw = await _runtime.evalAsync(script, timeout: _timeout);
    } on JsException catch (error) {
      throw StateError('Executable plugin call failed: ${error.message}');
    }
    if (raw is! String) {
      throw StateError(
        'Executable plugin function $functionName must return a JSON string.',
      );
    }
    return raw;
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _runtime.dispose();
  }
}

String _describe(Object error) {
  if (error is JsException) return error.message;
  final text = error.toString();
  return text.length <= 240 ? text : '${text.substring(0, 240)}...';
}

/// Convenience helper for callers that want a fail-closed loader explicitly.
ExecutablePluginLoader createDefaultExecutablePluginLoader() {
  return JsExecutablePluginLoader();
}
