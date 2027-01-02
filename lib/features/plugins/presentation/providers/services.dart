import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/core/logger/log_level.dart' show talkerProvider;
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/plugins/domain/services/plugin_capabilities.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/presentation/providers/data_access.dart';

/// Typed capability token for the host's executable plugin loader boundary.
const PluginServiceToken<ExecutablePluginLoader> executablePluginLoaderToken =
    PluginServiceToken<ExecutablePluginLoader>('plugins.executable_loader');

final pluginAssetLoaderProvider = Provider<PluginAssetLoader>(
  (ref) => const PluginAssetLoader(),
  name: 'pluginAssetLoader',
);

final pluginSettingsStoreProvider = Provider<PluginSettingsStore>(
  (ref) => PluginSettingsStore(ref.watch(kvStoreProvider)),
  name: 'pluginSettingsStore',
);

class PluginSettingsRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final pluginSettingsRevisionProvider =
    NotifierProvider<PluginSettingsRevision, int>(PluginSettingsRevision.new);

/// Loader used by the external plugin lifecycle to start isolated runtimes.
final pluginExecutableLoaderProvider = Provider<ExecutablePluginLoader>(
  (ref) => ref.watch(resolvedExecutablePluginLoaderProvider),
  name: 'pluginExecutableLoader',
);

/// Ed25519 trust store configured through `LUMINOUS_PLUGIN_TRUST_KEYS`.
///
/// Format: comma-separated `keyId:base64PublicKey` entries. Empty by default,
/// which makes executable package verification fail closed.
final pluginSignatureVerifierProvider = Provider<PluginSignatureVerifier>(
  (ref) => PluginSignatureVerifier.fromCompactString(
    const String.fromEnvironment('LUMINOUS_PLUGIN_TRUST_KEYS'),
  ),
  name: 'pluginSignatureVerifier',
);

/// Host capabilities that signed executable plugins may call through the
/// JSON-only `lumenHost.call(capability, method, payloadJson)` bridge.
///
/// A capability is injected only when the package manifest declares the
/// matching `plugin.capability` permission resource.
final pluginHostCapabilitiesProvider =
    Provider<List<ExecutablePluginCapability>>(
      (ref) => [
        ExecutablePluginCapability(
          id: 'storage.kv',
          permissionScope: 'plugin.capability',
          permissionResources: const ['storage.kv'],
          handler: (pluginId, method, payloadJson) =>
              _handleStorageCapability(ref, pluginId, method, payloadJson),
        ),
        ExecutablePluginCapability(
          id: 'core.logger',
          permissionScope: 'plugin.capability',
          permissionResources: const ['core.logger'],
          handler: (pluginId, method, payloadJson) =>
              _handleLoggerCapability(ref, pluginId, method, payloadJson),
        ),
      ],
      name: 'pluginHostCapabilities',
    );

final RegExp _capabilityKeyPattern = RegExp(
  r'^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$',
);

Map<String, Object?> _decodeCapabilityPayload(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! Map) {
    throw const FormatException('capability payload must be a JSON object');
  }
  return Map<String, Object?>.from(decoded);
}

String _scopedStorageKey(String pluginId, Object? rawKey) {
  if (rawKey is! String || !_capabilityKeyPattern.hasMatch(rawKey)) {
    throw const FormatException('storage.kv key is invalid');
  }
  return 'plugin.$pluginId.exec.$rawKey';
}

Future<String> _handleStorageCapability(
  Ref ref,
  String pluginId,
  String method,
  String payloadJson,
) async {
  final payload = _decodeCapabilityPayload(payloadJson);
  final key = _scopedStorageKey(pluginId, payload['key']);
  final store = ref.read(kvStoreProvider);
  switch (method) {
    case 'get':
      return jsonEncode({'value': store.getOrNull<Object?>(key)});
    case 'set':
      await store.set(key, payload['value']);
      return jsonEncode({'ok': true});
    case 'remove':
      await store.remove(key);
      return jsonEncode({'ok': true});
    case 'contains':
      return jsonEncode({'value': store.containsKey(key)});
    default:
      throw UnsupportedError('storage.kv method "$method" is not supported');
  }
}

Future<String> _handleLoggerCapability(
  Ref ref,
  String pluginId,
  String method,
  String payloadJson,
) async {
  final payload = _decodeCapabilityPayload(payloadJson);
  final rawMessage = payload['message'];
  if (rawMessage is! String || rawMessage.isEmpty) {
    throw const FormatException(
      'core.logger message must be a non-empty string',
    );
  }
  final message = rawMessage.length <= 4000
      ? rawMessage
      : '${rawMessage.substring(0, 4000)}...';
  final talker = ref.read(talkerProvider);
  switch (method) {
    case 'debug':
      talker.debug('[$pluginId] $message');
      break;
    case 'info':
      talker.info('[$pluginId] $message');
      break;
    case 'warning':
      talker.warning('[$pluginId] $message');
      break;
    case 'error':
      talker.error('[$pluginId] $message');
      break;
    default:
      throw UnsupportedError('core.logger method "$method" is not supported');
  }
  return jsonEncode({'ok': true});
}
