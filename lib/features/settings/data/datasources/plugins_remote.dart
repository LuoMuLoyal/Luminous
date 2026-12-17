import 'package:lucent_api/lucent_api.dart';

/// Thin remote transport for Lucent plugin directory / installs.
class PluginsRemoteDataSource {
  PluginsRemoteDataSource({required this.api});

  final PluginsApi api;

  Future<PluginDirectoryResponse> listDirectory({
    required String appVersion,
  }) async {
    final response = await api.listPluginDirectory(appVersion: appVersion);
    return _require(response.data, 'listPluginDirectory');
  }

  Future<PluginInstallListResponse> listInstalls() async {
    final response = await api.listPluginInstalls();
    return _require(response.data, 'listPluginInstalls');
  }

  Future<PluginInstallResponse> saveInstall({
    required String pluginId,
    required SavePluginInstallRequest request,
  }) async {
    final response = await api.savePluginInstall(
      pluginId: pluginId,
      savePluginInstallRequest: request,
    );
    return _require(response.data, 'savePluginInstall');
  }

  T _require<T>(T? data, String operation) {
    if (data == null) {
      throw StateError('$operation returned null body');
    }
    return data;
  }
}
