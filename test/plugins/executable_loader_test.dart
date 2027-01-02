import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jsf/jsf.dart' show JsException;
import 'package:luminous/features/plugins/data/executable_loader.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';

class _FakeScriptRuntime implements ExecutableScriptRuntime {
  _FakeScriptRuntime({
    this.evalError,
    this.invokeError,
    this.invokeResult = '{"ok":true}',
  });

  final Object? evalError;
  final Object? invokeError;
  Object? invokeResult;

  int evalCalls = 0;
  int evalAsyncCalls = 0;
  int disposeCalls = 0;
  final List<String> evalAsyncSources = <String>[];

  @override
  Object? eval(String source, {String filename = '<eval>'}) {
    evalCalls++;
    if (evalError != null) throw evalError!;
    return true;
  }

  @override
  Future<Object?> evalAsync(String source, {Duration? timeout}) async {
    evalAsyncCalls++;
    evalAsyncSources.add(source);
    if (invokeError != null) throw invokeError!;
    return invokeResult;
  }

  @override
  void dispose() => disposeCalls++;
}

class _RecordingFactory {
  _RecordingFactory(this.runtime);

  final _FakeScriptRuntime runtime;
  int calls = 0;
  Duration? timeout;
  int? memoryLimitBytes;
  int? maxStackSizeBytes;
  int? maxCallbacks;
  int? maxPendingFutures;
  int? maxModuleSourceBytes;

  ExecutableScriptRuntime call({
    required Duration timeout,
    required int memoryLimitBytes,
    required int maxStackSizeBytes,
    required int maxCallbacks,
    required int maxPendingFutures,
    required int maxModuleSourceBytes,
  }) {
    calls++;
    this.timeout = timeout;
    this.memoryLimitBytes = memoryLimitBytes;
    this.maxStackSizeBytes = maxStackSizeBytes;
    this.maxCallbacks = maxCallbacks;
    this.maxPendingFutures = maxPendingFutures;
    this.maxModuleSourceBytes = maxModuleSourceBytes;
    return runtime;
  }
}

ExecutablePluginPackageRequest _request(
  String source, {
  String pluginId = 'acme.demo',
  ExecutablePluginRuntime runtime = ExecutablePluginRuntime.javascript,
  String entrypoint = 'activate',
  List<int>? bytes,
}) {
  return ExecutablePluginPackageRequest(
    pluginId: pluginId,
    runtime: runtime,
    moduleBytes: bytes == null
        ? executablePluginSourceBytes(source)
        : Uint8List.fromList(bytes),
    entrypoint: entrypoint,
  );
}

void main() {
  test('web host rejects executable plugins fail-closed', () async {
    final fake = _FakeScriptRuntime();
    final factory = _RecordingFactory(fake);
    final loader = JsExecutablePluginLoader(
      web: true,
      runtimeFactory: factory.call,
    );
    final result = await loader.load(_request('globalThis.lumenPlugin = {};'));
    expect(result, isA<ExecutablePluginLoadRejected>());
    expect(
      (result as ExecutablePluginLoadRejected).reason,
      contains('disabled on web'),
    );
    expect(factory.calls, 0);
  });

  test('unsupported executable runtime is rejected', () async {
    final loader = JsExecutablePluginLoader(
      runtimeFactory: _RecordingFactory(_FakeScriptRuntime()).call,
    );
    final result = await loader.load(
      _request('', runtime: ExecutablePluginRuntime.wasm),
    );
    expect(result, isA<ExecutablePluginLoadRejected>());
    expect((result as ExecutablePluginLoadRejected).reason, contains('wasm'));
  });

  test('source size and UTF-8 are validated before starting runtime', () async {
    final factory = _RecordingFactory(_FakeScriptRuntime());
    final loader = JsExecutablePluginLoader(
      runtimeFactory: factory.call,
      maxSourceBytes: 8,
    );
    final tooLarge = await loader.load(_request('0123456789'));
    expect(tooLarge, isA<ExecutablePluginLoadRejected>());
    final invalidUtf8 = await loader.load(
      _request('', bytes: const [0xC3, 0x28]),
    );
    expect(invalidUtf8, isA<ExecutablePluginLoadRejected>());
    expect(factory.calls, 0);
  });

  test('loads plugin with budgets and JSON-only session boundary', () async {
    final fake = _FakeScriptRuntime(invokeResult: '{"sum":3}');
    final factory = _RecordingFactory(fake);
    final loader = JsExecutablePluginLoader(
      runtimeFactory: factory.call,
      timeout: const Duration(milliseconds: 250),
      memoryLimitBytes: 4 * 1024 * 1024,
      maxStackSizeBytes: 128 * 1024,
      maxCallbacks: 7,
      maxPendingFutures: 3,
      maxModuleSourceBytes: 4096,
    );
    final result = await loader.load(
      _request('globalThis.lumenPlugin = { activate() {}, add() {} };'),
    );
    expect(result, isA<ExecutablePluginLoadAccepted>());
    expect(factory.calls, 1);
    expect(factory.timeout, const Duration(milliseconds: 250));
    expect(factory.memoryLimitBytes, 4 * 1024 * 1024);
    expect(factory.maxStackSizeBytes, 128 * 1024);
    expect(factory.maxCallbacks, 7);
    expect(factory.maxPendingFutures, 3);
    expect(factory.maxModuleSourceBytes, 4096);
    expect(fake.evalCalls, 1);
    expect(fake.evalAsyncCalls, 1);

    final session = (result as ExecutablePluginLoadAccepted).session;
    expect(session.pluginId, 'acme.demo');
    expect(await session.invoke('add', '{"a":1,"b":2}'), '{"sum":3}');
    expect(fake.evalAsyncCalls, 2);
    final callScript = fake.evalAsyncSources.last;
    expect(callScript, contains('globalThis.lumenPlugin'));
    expect(callScript, contains('"add"'));
    expect(callScript, contains(r'{\"a\":1,\"b\":2}'));

    await session.close();
    await session.close();
    expect(fake.disposeCalls, 1);
    await expectLater(session.invoke('add', '{}'), throwsStateError);
  });

  test('rejects invalid function names and non-string results', () async {
    final fake = _FakeScriptRuntime();
    final loader = JsExecutablePluginLoader(
      runtimeFactory: _RecordingFactory(fake).call,
    );
    final accepted =
        await loader.load(_request('globalThis.lumenPlugin = {};'))
            as ExecutablePluginLoadAccepted;
    final session = accepted.session;
    fake.invokeResult = 42;
    await expectLater(
      session.invoke('bad-name; drop', '{}'),
      throwsArgumentError,
    );
    await expectLater(session.invoke('valid', '{}'), throwsStateError);
    await session.close();
  });

  test('load failure disposes runtime and returns rejected', () async {
    final evalFailure = _FakeScriptRuntime(
      evalError: JsException('syntax error'),
    );
    final failureLoader = JsExecutablePluginLoader(
      runtimeFactory: _RecordingFactory(evalFailure).call,
    );
    final failed = await failureLoader.load(
      _request('globalThis.lumenPlugin = {};'),
    );
    expect(failed, isA<ExecutablePluginLoadRejected>());
    expect(
      (failed as ExecutablePluginLoadRejected).reason,
      contains('syntax error'),
    );
    expect(evalFailure.disposeCalls, 1);

    final invokeFailure = _FakeScriptRuntime(
      invokeError: JsException('activate failed'),
    );
    final activateLoader = JsExecutablePluginLoader(
      runtimeFactory: _RecordingFactory(invokeFailure).call,
    );
    final rejected = await activateLoader.load(
      _request('globalThis.lumenPlugin = {};'),
    );
    expect(rejected, isA<ExecutablePluginLoadRejected>());
    expect(
      (rejected as ExecutablePluginLoadRejected).reason,
      contains('activate failed'),
    );
    expect(invokeFailure.disposeCalls, 1);
  });

  test('fail-closed loader never touches source bytes', () async {
    const loader = FailClosedExecutablePluginLoader();
    final result = await loader.load(_request('globalThis.lumenPlugin = {};'));
    expect(result, isA<ExecutablePluginLoadRejected>());
    expect(
      (result as ExecutablePluginLoadRejected).reason,
      FailClosedExecutablePluginLoader.rejectionReason,
    );
  });

  final jsfPath = Platform.environment['JSF_LIBRARY_PATH'];
  test(
    'real QuickJS runtime loads and invokes an executable plugin',
    () async {
      final loader = JsExecutablePluginLoader(
        timeout: const Duration(seconds: 1),
        memoryLimitBytes: 8 * 1024 * 1024,
      );
      final accepted =
          await loader.load(
                _request('''
globalThis.lumenPlugin = {
  activate(input) {
    return JSON.stringify({ready: true, input: JSON.parse(input)});
  },
  add(input) {
    const value = JSON.parse(input);
    return JSON.stringify({sum: value.a + value.b});
  },
};
'''),
              )
              as ExecutablePluginLoadAccepted;
      final session = accepted.session;
      expect(await session.invoke('add', '{"a":2,"b":3}'), '{"sum":5}');
      await session.close();
    },
    skip: jsfPath == null
        ? 'Set JSF_LIBRARY_PATH to the jsf native library to run.'
        : false,
  );
}
