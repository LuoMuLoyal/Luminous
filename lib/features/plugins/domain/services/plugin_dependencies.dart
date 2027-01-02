import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Resolves manifest dependencies into effective enable flags.
///
/// A plugin is effectively enabled only when it is enabled itself and every
/// declared dependency is effectively enabled. Missing dependencies and
/// dependency cycles disable the dependent plugin instead of activating a
/// broken tree.
List<PluginListEntry> resolvePluginDependencies(List<PluginListEntry> entries) {
  final byId = <String, PluginListEntry>{
    for (final entry in entries) entry.directory.id: entry,
  };
  final memo = <String, bool>{};

  bool isEffectivelyEnabled(String id, Set<String> visiting) {
    final cached = memo[id];
    if (cached != null) return cached;
    final entry = byId[id];
    if (entry == null || !entry.enabled) {
      memo[id] = false;
      return false;
    }
    if (!visiting.add(id)) return false;
    var enabled = true;
    for (final dependency in entry.directory.dependencies.plugins) {
      if (!isEffectivelyEnabled(dependency, visiting)) {
        enabled = false;
        break;
      }
    }
    visiting.remove(id);
    memo[id] = enabled;
    return enabled;
  }

  return [
    for (final entry in entries)
      if (!entry.enabled)
        entry
      else
        PluginListEntry(
          directory: entry.directory,
          install: entry.install,
          enabled: isEffectivelyEnabled(entry.directory.id, <String>{}),
        ),
  ];
}
