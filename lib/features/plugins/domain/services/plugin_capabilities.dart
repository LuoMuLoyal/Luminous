import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Handles one JSON-only host capability call made by an executable plugin.
typedef ExecutablePluginCapabilityHandler =
    Future<String> Function(String pluginId, String method, String payloadJson);

/// A host capability that may be exposed to signed executable plugins.
///
/// Exposure is permission-gated: a capability is injected only when the plugin
/// manifest declares [permissionScope] and, when [permissionResources] is
/// non-empty, one of those resources.
class ExecutablePluginCapability {
  const ExecutablePluginCapability({
    required this.id,
    required this.permissionScope,
    this.permissionResources = const <String>[],
    required this.handler,
  });

  final String id;
  final String permissionScope;
  final List<String> permissionResources;
  final ExecutablePluginCapabilityHandler handler;

  bool isGrantedBy(List<PluginPermission> permissions) {
    return permissions.any((permission) {
      if (permission.scope != permissionScope) return false;
      if (permissionResources.isEmpty) return true;
      return permission.resources.isNotEmpty &&
          permissionResources.any(permission.resources.contains);
    });
  }
}
