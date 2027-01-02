import 'package:luminous/core/network/client/dio_client.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/plugins/runtime.dart';

/// Factory contract for constructing the configured Lucent HTTP client.
abstract interface class LucentClientFactory {
  LucentDioClient create({
    required String baseUrl,
    required LucentSessionStore sessionStore,
    required String Function() localeResolver,
    required void Function(String traceId) onTraceId,
  });
}

/// Builtin implementation backed by [LucentDioClient].
class HostLucentClientFactory implements LucentClientFactory {
  const HostLucentClientFactory();

  @override
  LucentDioClient create({
    required String baseUrl,
    required LucentSessionStore sessionStore,
    required String Function() localeResolver,
    required void Function(String traceId) onTraceId,
  }) {
    return LucentDioClient(
      baseUrl: baseUrl,
      sessionStore: sessionStore,
      localeResolver: localeResolver,
      onTraceId: onTraceId,
    );
  }
}

/// Typed capability token for the network client factory service.
const PluginServiceToken<LucentClientFactory> networkClientFactoryToken =
    PluginServiceToken<LucentClientFactory>('network.client_factory');
