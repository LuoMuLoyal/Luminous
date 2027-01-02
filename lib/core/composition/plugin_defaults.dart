import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Resolves a plugin's default enabled state before async directory loading
/// finishes. The composition root overrides this with the generated bundled
/// manifest catalog; the default keeps isolated widget tests disabled.
typedef PluginDefaultEnabled = bool Function(String pluginId);

final pluginDefaultEnabledProvider = Provider<PluginDefaultEnabled>(
  (ref) =>
      (_) => false,
  name: 'pluginDefaultEnabled',
);
