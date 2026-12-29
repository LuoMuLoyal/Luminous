import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/auth/auth.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/push_handlers.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/app/settings_adapters.dart';
import 'package:luminous/app/sync_handlers.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/database/sync/handlers.dart';
import 'package:luminous/core/push/message_handler.dart'
    show pushNavigateProvider;

/// Overrides for the root [ProviderScope]: binds the feature-backed adapter to
/// every feature-free core seam.
///
/// `lib/app/` is the composition root, so it is the only layer allowed to see
/// both `lib/core` interfaces and their `lib/features` implementations.
///
/// **Must be passed to `ProviderContainer(overrides: ...)`**, not applied to an
/// already-created container: Riverpod 3's `updateOverrides` may only *replace*
/// the overrides a container was built with (adding one trips
/// `_debugOverridesLength == overrides.length`), so a container created bare
/// can never receive them afterwards.
///
/// 住在独立文件而不放进 `auth_session_adapter.dart`：这里需要
/// `appRouterProvider`（`app/router.dart`），而 feature 侧会经
/// `session_state.dart` 反向 re-export 会话适配器；两者放在同一文件会让
/// router → feature routes → pages → session adapter → router 成环。
List<Override> appProviderOverrides(ProviderContainer container) => [
  authSessionGatewayProvider.overrideWithValue(
    FeatureAuthSessionGateway(container.read(authRepositoryProvider)),
  ),
  syncHandlerRegistrarsProvider.overrideWithValue(appSyncHandlerRegistrars),
  ...pushProviderOverrides(container),
  // `core/push` 声明一个空的跳转动作，真正的路由跳转在这里接上。
  pushNavigateProvider.overrideWithValue(
    (route) => container.read(appRouterProvider).go(route),
  ),
  ...settingsProviderOverrides(container),
  ...compositionProviderOverrides(),
];

/// Builds the root container with [appProviderOverrides] already installed.
///
/// The container is needed to assemble the overrides (`container.read(A)` feeds
/// an override of `B`) while the overrides must exist at construction time.
/// The resolution: a bare throw-away container supplies the read side, and the
/// real one is created with the resulting list. Both see the same code, so the
/// only state that matters — the provider instances — is identical.
ProviderContainer buildRootContainer() {
  final probe = ProviderContainer();
  final overrides = appProviderOverrides(probe);
  probe.dispose();
  return ProviderContainer(overrides: overrides);
}
