import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/plugins/host_services.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

void _bindStorageService(PluginContext context, Ref ref) {
  context.provide(kvStoreToken, const DeferredKvStoreService());
}

/// Builtin host services provided as typed plugin services. Tests and host
/// variants can override this provider to swap providers.
final hostPluginServiceBindersProvider = Provider<List<HostServiceBinding>>(
  (ref) => [
    const HostServiceBinding(
      pluginId: OfficialPluginIds.storageCore,
      bind: _bindStorageService,
    ),
  ],
  name: 'hostPluginServiceBinders',
);
