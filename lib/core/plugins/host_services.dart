import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Binds one or more host-backed services inside an active plugin scope.
typedef HostServiceBinder = void Function(PluginContext context, Ref ref);

/// Service contributions attached to a builtin plugin manifest id.
class HostServiceBinding {
  const HostServiceBinding({required this.pluginId, required this.bind});

  final String pluginId;
  final HostServiceBinder bind;
}
