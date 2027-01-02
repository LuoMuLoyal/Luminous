import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/plugins/hosts.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Process-wide Cordis-style plugin kernel owned by the root provider scope.
final pluginRuntimeProvider = Provider<PluginRuntime>((ref) {
  final runtime = PluginRuntime();
  ref.onDispose(runtime.dispose);
  return runtime;
});

/// Builtin host feature modules compiled into the application bundle.
final hostPluginModulesProvider = Provider<List<HostPluginModule>>(
  (ref) => builtinHostPluginModules,
  name: 'hostPluginModules',
);
