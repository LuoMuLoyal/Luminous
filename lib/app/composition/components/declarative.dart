import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/app/composition/components/declarative_surface.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Registers manifest-declared components whose `render.engine` is `a2ui`.
///
/// Builtin descriptors win when an id already exists. Unsupported engines are
/// skipped so an unknown future renderer never breaks startup.
void registerDeclarativePluginComponents(
  ComponentRegistry registry,
  Iterable<PluginListEntry> entries,
) {
  for (final entry in entries) {
    if (!entry.enabled) continue;
    for (final component in entry.directory.contributions.components) {
      final render = component.render;
      if (render == null || render.isEmpty) continue;
      if (render['engine'] != 'a2ui') continue;

      final id = ComponentId(component.id);
      if (!id.isValid || registry.contains(id)) continue;
      registry.register(
        RegisteredComponent(
          id: id,
          supportedSizes: _supportedSizes(component.sizes),
          defaultConfig: const {},
          build:
              (
                BuildContext context,
                WidgetRef ref,
                ComponentRenderContext renderContext,
                Map<String, Object?> config,
              ) {
                return PluginDeclarativeSurface(
                  key: ValueKey('plugin-${entry.directory.id}-${component.id}'),
                  pluginId: entry.directory.id,
                  pluginPath: entry.directory.path,
                  component: component,
                  surface: renderContext.surface,
                );
              },
        ),
      );
    }
  }
}

Set<ComponentSize> _supportedSizes(List<String> raw) {
  final sizes = <ComponentSize>{
    for (final value in raw) ?ComponentSize.fromWire(value),
  };
  if (sizes.isEmpty) {
    return const {
      ComponentSize.compact,
      ComponentSize.regular,
      ComponentSize.wide,
    };
  }
  return sizes;
}
