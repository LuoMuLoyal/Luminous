import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:pub_semver/pub_semver.dart';

/// Host `pluginApi` version this Luminous build implements (Lucent
/// `HOST_PLUGIN_API`).
const kHostPluginApi = '1.0.0';

/// One version row from `plugins/index.json` before manifest extras are merged.
class PluginIndexVersion {
  const PluginIndexVersion({
    required this.version,
    required this.minAppVersion,
    required this.pluginApi,
    required this.path,
  });

  final String version;
  final String minAppVersion;
  final String pluginApi;
  final String path;
}

/// Picks the newest index version compatible with [appVersion] and
/// [hostPluginApi], skipping [blocked] versions (Obsidian / Lucent style).
PluginIndexVersion? selectCompatibleVersion({
  required List<PluginIndexVersion> versions,
  required String appVersion,
  required String hostPluginApi,
  required Set<String> blockedVersions,
}) {
  final app = _tryParseVersion(appVersion);
  final hostApi = _tryParseVersion(hostPluginApi);
  if (app == null || hostApi == null) return null;

  final candidates = <PluginIndexVersion>[];
  for (final version in versions) {
    if (blockedVersions.contains(version.version)) continue;
    final minApp = _tryParseVersion(version.minAppVersion);
    if (minApp == null) continue;
    if (app < minApp) continue;
    final constraint = _tryParseConstraint(version.pluginApi);
    if (constraint == null || !constraint.allows(hostApi)) continue;
    candidates.add(version);
  }
  if (candidates.isEmpty) return null;
  candidates.sort(
    (left, right) =>
        Version.parse(right.version).compareTo(Version.parse(left.version)),
  );
  return candidates.first;
}

/// Builds a directory item from index metadata + validated `plugin.json`.
PluginDirectoryItem directoryItemFromManifest({
  required String id,
  required Map<String, String> name,
  required Map<String, String>? description,
  required String publisher,
  required PluginTier tier,
  required PluginKind kind,
  required PluginIndexVersion chosen,
  required List<PluginPermission> permissions,
  required bool removable,
  required bool safetyCritical,
  required bool defaultEnabled,
  PluginNetworkDeclaration network = const PluginNetworkDeclaration(),
  PluginContributions contributions = PluginContributions.empty,
  PluginDependencyDeclaration dependencies =
      const PluginDependencyDeclaration(),
}) {
  return PluginDirectoryItem(
    id: id,
    name: name,
    description: description,
    publisher: publisher,
    tier: tier,
    kind: kind,
    version: chosen.version,
    minAppVersion: chosen.minAppVersion,
    pluginApi: chosen.pluginApi,
    path: chosen.path,
    permissions: permissions,
    removable: removable,
    safetyCritical: safetyCritical,
    defaultEnabled: defaultEnabled,
    network: network,
    contributions: contributions,
    dependencies: dependencies,
  );
}

Version? _tryParseVersion(String raw) {
  try {
    return Version.parse(raw);
  } on FormatException {
    try {
      // Strip build metadata / pre-release noise from package_info strings.
      return Version.parse(raw.split('+').first);
    } on FormatException {
      return null;
    }
  }
}

VersionConstraint? _tryParseConstraint(String raw) {
  try {
    return VersionConstraint.parse(raw);
  } on FormatException {
    // node-semver accepts `^1`; pub_semver needs `^1.0.0`.
    final caret = RegExp(r'^\^(\d+)(?:\.(\d+))?(?:\.(\d+))?$').firstMatch(raw);
    if (caret == null) return null;
    final major = caret.group(1)!;
    final minor = caret.group(2) ?? '0';
    final patch = caret.group(3) ?? '0';
    try {
      return VersionConstraint.parse('^$major.$minor.$patch');
    } on FormatException {
      return null;
    }
  }
}
