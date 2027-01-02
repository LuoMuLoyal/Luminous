import 'package:flutter/foundation.dart';
import 'package:luminous/core/plugins/bindings.dart';

/// Releases one registration made by a plugin.
typedef PluginDisposer = void Function();

/// Typed identity for a swappable capability (service definition).
///
/// Mirrors a Cordis service key: a plugin provides a value under a token and
/// consumers resolve it through [PluginRuntime.service]. Replacing a provider
/// only swaps the value under the same token.
@immutable
class PluginServiceToken<T> {
  const PluginServiceToken(this.name);

  final String name;

  @override
  String toString() => 'PluginServiceToken($name)';
}

/// Lifecycle event emitted after a plugin activation succeeds.
const PluginEventToken<String> pluginActivatedEvent = PluginEventToken<String>(
  'plugin.activated',
);

/// Lifecycle event emitted after a plugin unload unwinds its effects.
const PluginEventToken<String> pluginDeactivatedEvent =
    PluginEventToken<String>('plugin.deactivated');

/// Typed identity for a plugin event channel.
@immutable
class PluginEventToken<T> {
  const PluginEventToken(this.name);

  final String name;

  @override
  String toString() => 'PluginEventToken($name)';
}

/// A collection of reversible effects owned by one activation.
///
/// Effects unwind in reverse registration order. Adding an effect after the
/// scope was disposed runs its disposer immediately, so a late callback never
/// leaks a registration past unload.
class PluginEffectScope {
  final List<PluginDisposer> _disposers = <PluginDisposer>[];
  bool _disposed = false;

  bool get isDisposed => _disposed;
  int get length => _disposers.length;

  void add(PluginDisposer disposer) {
    if (_disposed) {
      disposer();
      return;
    }
    _disposers.add(disposer);
  }

  /// Disposes every effect in reverse order. Continues after a failing
  /// disposer and rethrows the first error once cleanup is complete.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final disposers = List<PluginDisposer>.of(_disposers.reversed);
    _disposers.clear();
    Object? firstError;
    StackTrace? firstStack;
    for (final disposer in disposers) {
      try {
        disposer();
      } catch (error, stackTrace) {
        firstError ??= error;
        firstStack ??= stackTrace;
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStack!);
    }
  }
}

/// Typed event bus with listener ownership tracked by the plugin scope.
class PluginEventBus {
  final Map<PluginEventToken<dynamic>, List<void Function(dynamic)>>
  _listeners = <PluginEventToken<dynamic>, List<void Function(dynamic)>>{};

  PluginDisposer on<T>(PluginEventToken<T> token, void Function(T) listener) {
    final slot = _listeners.putIfAbsent(
      token,
      () => <void Function(dynamic)>[],
    );
    void wrapped(dynamic event) => listener(event as T);
    slot.add(wrapped);
    return () => slot.remove(wrapped);
  }

  /// Emits [payload] to a snapshot of current listeners.
  void emit<T>(PluginEventToken<T> token, T payload) {
    final slot = _listeners[token];
    if (slot == null || slot.isEmpty) return;
    for (final listener in List<void Function(dynamic)>.of(slot)) {
      listener(payload);
    }
  }

  bool hasListeners<T>(PluginEventToken<T> token) =>
      _listeners[token]?.isNotEmpty ?? false;

  int listenerCount<T>(PluginEventToken<T> token) =>
      _listeners[token]?.length ?? 0;
}

/// Per-plugin activation context passed to a plugin's activate callback.
///
/// Every registration is a reversible effect on [scope]; unloading the plugin
/// unwinds services, event listeners and any host binding registered through
/// [addDisposer].
class PluginContext {
  PluginContext({
    required this.pluginId,
    required this.runtime,
    required this.scope,
  });

  final String pluginId;
  final PluginRuntime runtime;
  final PluginEffectScope scope;

  /// Registers an arbitrary reversible effect bound to this plugin.
  void addDisposer(PluginDisposer disposer) => scope.add(disposer);

  /// Provides [service] for [token] until this plugin unloads, restoring any
  /// previous provider (or removing the token when none existed).
  void provide<T>(PluginServiceToken<T> token, T service) {
    runtime._provide(this, token, service);
  }

  /// Provides a lazily-created service; [create] runs on first resolution and
  /// is retried after a throw. Unloading removes the entry without resolving.
  void provideLazy<T>(PluginServiceToken<T> token, T Function() create) {
    runtime._provideLazy(this, token, create);
  }

  /// Subscribes to a typed event channel until this plugin unloads.
  void listen<T>(PluginEventToken<T> token, void Function(T) listener) {
    final unsubscribe = runtime.events.on(token, listener);
    scope.add(unsubscribe);
  }

  /// Emits an event through the shared runtime bus.
  void emit<T>(PluginEventToken<T> token, T payload) {
    runtime.events.emit(token, payload);
  }
}

/// A built-in host feature packaged as a plugin module.
///
/// Host features implement this instead of being wired directly into the
/// composition root: the runtime activates the module only while its manifest
/// plugin is enabled, and deactivation unwinds everything it registered.
abstract class HostPluginModule {
  const HostPluginModule();

  String get id;

  /// Plugin ids that must already be active before this module may activate.
  List<String> get dependsOn => const <String>[];

  void activate(PluginContext context);
}

/// Builtin host module backed by an activate callback.
class CallbackHostPluginModule extends HostPluginModule {
  const CallbackHostPluginModule({
    required this.id,
    required this.onActivate,
    this.dependsOn = const <String>[],
  });

  @override
  final String id;

  @override
  final List<String> dependsOn;

  final void Function(PluginContext context) onActivate;

  @override
  void activate(PluginContext context) => onActivate(context);
}

/// One activation record for a loaded plugin.
class PluginActivation {
  const PluginActivation({required this.pluginId, required this.context});

  final String pluginId;
  final PluginContext context;
}

class _ServiceEntry {
  _ServiceEntry.value({required this.pluginId, this.value})
    : factory = null,
      _resolved = true;

  _ServiceEntry.lazy({required this.pluginId, required this.factory})
    : _resolved = false;

  final String pluginId;
  final Object? Function()? factory;
  Object? value;
  bool _resolved;

  Object? resolve() {
    if (_resolved) return value;
    final resolved = factory!();
    value = resolved;
    _resolved = true;
    return resolved;
  }
}

/// Cordis-style plugin kernel: plugin activations, typed services, typed
/// events, and reversible effects.
///
/// It extends [ChangeNotifier] so Riverpod seams can rebuild when the plugin
/// tree or a service provider changes.
class PluginRuntime extends ChangeNotifier {
  final PluginEventBus events = PluginEventBus();
  final PluginBindings bindings = PluginBindings();
  final Map<String, PluginActivation> _activations =
      <String, PluginActivation>{};
  final Map<PluginServiceToken<dynamic>, List<_ServiceEntry>> _services =
      <PluginServiceToken<dynamic>, List<_ServiceEntry>>{};
  bool _disposing = false;

  List<String> get activePluginIds =>
      List<String>.unmodifiable(_activations.keys);

  bool isActive(String pluginId) => _activations.containsKey(pluginId);

  PluginContext? contextOf(String pluginId) => _activations[pluginId]?.context;

  /// Activates [pluginId] with [activate]. Throws when dependencies are not
  /// active; an already active plugin is unloaded first so reactivation is
  /// always a clean effect scope.
  void activate(
    String pluginId,
    void Function(PluginContext context) activate, {
    List<String> dependsOn = const <String>[],
  }) {
    for (final dependency in dependsOn) {
      if (!isActive(dependency)) {
        throw StateError('Plugin $pluginId requires active plugin $dependency');
      }
    }
    if (_activations.containsKey(pluginId)) {
      deactivate(pluginId);
    }
    final scope = PluginEffectScope();
    final context = PluginContext(
      pluginId: pluginId,
      runtime: this,
      scope: scope,
    );
    _activations[pluginId] = PluginActivation(
      pluginId: pluginId,
      context: context,
    );
    _notify();
    try {
      activate(context);
    } catch (_) {
      _removeActivation(pluginId);
      scope.dispose();
      rethrow;
    }
    events.emit(pluginActivatedEvent, pluginId);
  }

  /// Activates a [HostPluginModule] under its manifest plugin id.
  void activateModule(HostPluginModule module) {
    activate(module.id, module.activate, dependsOn: module.dependsOn);
  }

  /// Unloads [pluginId] and unwinds every effect in reverse order.
  bool deactivate(String pluginId) {
    final activation = _removeActivation(pluginId);
    if (activation == null) return false;
    activation.context.scope.dispose();
    events.emit(pluginDeactivatedEvent, pluginId);
    return true;
  }

  void deactivateAll() {
    for (final pluginId in _activations.keys.toList().reversed) {
      deactivate(pluginId);
    }
  }

  PluginActivation? _removeActivation(String pluginId) {
    final activation = _activations.remove(pluginId);
    if (activation == null) return null;
    _removeServicesOf(pluginId);
    _notify();
    return activation;
  }

  void _provide<T>(
    PluginContext context,
    PluginServiceToken<T> token,
    T service,
  ) {
    if (_activations[context.pluginId]?.context != context) {
      throw StateError(
        'Plugin ${context.pluginId} attempted to provide ${token.name} '
        'outside its active scope',
      );
    }
    final slot = _services.putIfAbsent(token, () => <_ServiceEntry>[]);
    final entry = _ServiceEntry.value(
      pluginId: context.pluginId,
      value: service,
    );
    _registerServiceEntry(context, token, slot, entry);
  }

  void _provideLazy<T>(
    PluginContext context,
    PluginServiceToken<T> token,
    T Function() create,
  ) {
    if (_activations[context.pluginId]?.context != context) {
      throw StateError(
        'Plugin ${context.pluginId} attempted to provide ${token.name} '
        'outside its active scope',
      );
    }
    final slot = _services.putIfAbsent(token, () => <_ServiceEntry>[]);
    final entry = _ServiceEntry.lazy(
      pluginId: context.pluginId,
      factory: create,
    );
    _registerServiceEntry(context, token, slot, entry);
  }

  void _registerServiceEntry(
    PluginContext context,
    PluginServiceToken<dynamic> token,
    List<_ServiceEntry> slot,
    _ServiceEntry entry,
  ) {
    slot.add(entry);
    context.scope.add(() {
      slot.remove(entry);
      if (slot.isEmpty) _services.remove(token);
      _notify();
    });
    _notify();
  }

  void _removeServicesOf(String pluginId) {
    _services.removeWhere((_, entries) {
      entries.removeWhere((entry) => entry.pluginId == pluginId);
      return entries.isEmpty;
    });
  }

  /// Whether an active plugin currently provides [token].
  bool provides<T>(PluginServiceToken<T> token) {
    final slot = _services[token];
    return slot != null && slot.isNotEmpty;
  }

  /// Current provider value for [token], or null when no plugin provides it.
  T? maybeService<T>(PluginServiceToken<T> token) {
    final slot = _services[token];
    if (slot == null || slot.isEmpty) return null;
    return slot.last.resolve() as T?;
  }

  /// Current provider value for [token]; throws when missing.
  T service<T>(PluginServiceToken<T> token) {
    final value = maybeService(token);
    if (value == null) {
      throw StateError('No active plugin provides ${token.name}');
    }
    return value;
  }

  /// The plugin id currently providing [token], if any.
  String? providerOf<T>(PluginServiceToken<T> token) {
    final slot = _services[token];
    if (slot == null || slot.isEmpty) return null;
    return slot.last.pluginId;
  }

  void _notify() {
    if (!_disposing) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposing) return;
    _disposing = true;
    for (final pluginId in _activations.keys.toList().reversed) {
      final activation = _activations.remove(pluginId);
      activation?.context.scope.dispose();
    }
    _services.clear();
    bindings.dispose();
    super.dispose();
  }
}

/// Synchronizes active host plugin modules with the enabled manifest ids.
///
/// Modules leaving the desired set are deactivated in reverse activation
/// order. New modules activate after their dependencies (recursively) so a
/// fresh start does not depend on declaration order. [extraActivators] binds
/// host-provided services into the same plugin effect scope.
void syncHostPluginModules({
  required PluginRuntime runtime,
  required Iterable<HostPluginModule> modules,
  required Set<String> enabledPluginIds,
  Map<String, List<void Function(PluginContext)>> extraActivators = const {},
}) {
  final byId = <String, HostPluginModule>{};
  for (final module in modules) {
    byId[module.id] = module;
  }
  final allIds = <String>{...byId.keys, ...extraActivators.keys};
  final desired = <String>{
    for (final id in enabledPluginIds)
      if (allIds.contains(id)) id,
  };

  for (final activeId in runtime.activePluginIds.reversed.toList()) {
    if (allIds.contains(activeId) && !desired.contains(activeId)) {
      runtime.deactivate(activeId);
    }
  }

  final done = <String>{};
  final visiting = <String>{};
  void ensure(String id) {
    if (done.contains(id)) return;
    if (runtime.isActive(id)) {
      done.add(id);
      return;
    }
    if (!visiting.add(id)) {
      throw StateError('Plugin dependency cycle at $id');
    }
    final module = byId[id];
    final extras =
        extraActivators[id] ?? const <void Function(PluginContext)>[];
    if (module == null && extras.isEmpty) {
      throw StateError('Unknown host plugin module $id');
    }
    for (final dependency in module?.dependsOn ?? const <String>[]) {
      if (allIds.contains(dependency) && desired.contains(dependency)) {
        ensure(dependency);
      } else if (!runtime.isActive(dependency)) {
        throw StateError('Plugin $id depends on inactive $dependency');
      }
    }
    runtime.activate(id, (context) {
      module?.activate(context);
      for (final extra in extras) {
        extra(context);
      }
    }, dependsOn: module?.dependsOn ?? const <String>[]);
    visiting.remove(id);
    done.add(id);
  }

  for (final id in allIds) {
    if (desired.contains(id)) ensure(id);
  }
}
