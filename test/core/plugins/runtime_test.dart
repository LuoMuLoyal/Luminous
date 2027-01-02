import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/plugins/runtime.dart';

const _greeting = PluginServiceToken<String>('greeting');
const _counter = PluginServiceToken<int>('counter');
const _event = PluginEventToken<String>('demo.event');

void main() {
  test('activates plugins and disposes every effect on unload', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    final events = <String>[];

    runtime
      ..activate('host', (context) {
        context
          ..provide(_greeting, 'host')
          ..listen(_event, events.add);
      })
      ..activate('consumer', (context) {
        context.addDisposer(() => events.add('consumer-disposed'));
      }, dependsOn: ['host']);

    expect(runtime.activePluginIds, ['host', 'consumer']);
    expect(runtime.service(_greeting), 'host');
    expect(runtime.providerOf(_greeting), 'host');

    runtime.events.emit(_event, 'one');
    expect(events, ['one']);

    expect(runtime.deactivate('consumer'), isTrue);
    expect(runtime.isActive('consumer'), isFalse);
    expect(events, ['one', 'consumer-disposed']);

    runtime.deactivate('host');
    expect(runtime.provides(_greeting), isFalse);
    runtime.events.emit(_event, 'two');
    expect(events, ['one', 'consumer-disposed']);
  });

  test('service replacement restores the previous provider on unload', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    final notifications = <int>[];
    runtime.addListener(
      () => notifications.add(runtime.activePluginIds.length),
    );

    runtime.activate('base', (context) {
      context.provide(_greeting, 'base');
    });
    expect(runtime.service(_greeting), 'base');

    runtime.activate('override', (context) {
      context.provide(_greeting, 'override');
    });
    expect(runtime.service(_greeting), 'override');
    expect(runtime.providerOf(_greeting), 'override');

    runtime.deactivate('override');
    expect(runtime.service(_greeting), 'base');
    expect(runtime.providerOf(_greeting), 'base');

    runtime.deactivate('base');
    expect(runtime.maybeService(_greeting), isNull);
    expect(() => runtime.service(_greeting), throwsStateError);
    expect(notifications, isNotEmpty);
  });

  test(
    'requires dependencies to be active and rolls back failed activation',
    () {
      final runtime = PluginRuntime();
      addTearDown(runtime.dispose);

      expect(
        () => runtime.activate('consumer', (_) {}, dependsOn: ['missing']),
        throwsStateError,
      );
      expect(runtime.isActive('consumer'), isFalse);

      var disposed = false;
      expect(
        () => runtime.activate('broken', (context) {
          context
            ..provide(_counter, 1)
            ..addDisposer(() => disposed = true);
          throw StateError('boom');
        }),
        throwsStateError,
      );
      expect(runtime.isActive('broken'), isFalse);
      expect(runtime.provides(_counter), isFalse);
      expect(disposed, isTrue);
    },
  );

  test('reactivation replaces the previous activation scope', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    final events = <String>[];

    runtime.activate('p', (context) {
      context
        ..provide(_greeting, 'first')
        ..listen(_event, (value) => events.add('first:$value'));
    });
    runtime.activate('p', (context) {
      context
        ..provide(_greeting, 'second')
        ..listen(_event, (value) => events.add('second:$value'));
    });

    runtime.events.emit(_event, 'x');
    expect(events, ['second:x']);
    expect(runtime.service(_greeting), 'second');
  });

  test('effect scope disposes in reverse order and tolerates late effects', () {
    final scope = PluginEffectScope();
    final order = <int>[];
    scope
      ..add(() => order.add(1))
      ..add(() => order.add(2));
    scope.dispose();
    expect(order, [2, 1]);

    var late = false;
    scope.add(() => late = true);
    expect(late, isTrue);
    expect(scope.isDisposed, isTrue);
  });

  test('lazy services resolve once and unwind on unload', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    var created = 0;
    runtime.activate('lazy', (context) {
      context.provideLazy(_greeting, () => 'lazy-${++created}');
    });
    expect(created, 0);
    expect(runtime.service(_greeting), 'lazy-1');
    expect(runtime.service(_greeting), 'lazy-1');
    expect(created, 1);
    runtime.deactivate('lazy');
    expect(runtime.maybeService(_greeting), isNull);
  });

  test('emits typed lifecycle events when plugins activate and unload', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    final lifecycle = <String>[];
    runtime.events
      ..on(pluginActivatedEvent, (id) => lifecycle.add('+$id'))
      ..on(pluginDeactivatedEvent, (id) => lifecycle.add('-$id'));

    runtime.activate('a', (_) {});
    runtime.deactivate('a');
    runtime.activate('b', (_) {});
    runtime.deactivate('b');

    expect(lifecycle, ['+a', '-a', '+b', '-b']);
  });

  test('host plugin module activates through the runtime', () {
    final runtime = PluginRuntime();
    addTearDown(runtime.dispose);
    final module = _GreetingModule();
    runtime.activateModule(module);
    expect(runtime.service(_greeting), 'module');
    runtime.deactivate(module.id);
    expect(runtime.maybeService(_greeting), isNull);
  });
}

class _GreetingModule extends HostPluginModule {
  @override
  String get id => 'test.greeting';

  @override
  void activate(PluginContext context) {
    context.provide(_greeting, 'module');
  }
}
