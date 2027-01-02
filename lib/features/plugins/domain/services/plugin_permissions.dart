import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';

/// Returns human-readable permission violations for a plugin's [contributions]
/// against its declared [permissions].
///
/// Contributions are only allowed when the manifest declares the matching
/// scope (and resource, when the contribution has a stable identifier). An
/// empty list means every contribution is covered.
List<String> pluginContributionPermissionViolations({
  required PluginContributions contributions,
  required List<PluginPermission> permissions,
}) {
  bool allows(String scope, [String? resource]) {
    return permissions.any((permission) {
      if (permission.scope != scope) return false;
      if (resource == null || resource.isEmpty) return true;
      return permission.resources.isEmpty ||
          permission.resources.contains(resource);
    });
  }

  final violations = <String>[];

  if (contributions.components.isNotEmpty) {
    final hasReadScope = permissions.any(
      (permission) => permission.scope.endsWith('.read'),
    );
    if (!hasReadScope) {
      violations.add('components require a declared *.read permission');
    }
  }

  for (final layout in contributions.layoutTemplates) {
    if (!allows('layout.write', layout.surface)) {
      violations.add(
        'layoutTemplates[${layout.id}] requires layout.write for '
        '${layout.surface}',
      );
    }
  }

  for (final skill in contributions.skills) {
    final slug = _skillSlug(skill.path);
    if (!allows('assistant.skills', slug)) {
      violations.add(
        'skills[${skill.path}] requires assistant.skills for $slug',
      );
    }
  }

  for (final connector in contributions.connectors) {
    if (!allows('assistant.connectors', connector.slug)) {
      violations.add(
        'connectors[${connector.slug}] requires assistant.connectors for '
        '${connector.slug}',
      );
    }
  }

  for (final tool in contributions.tools) {
    if (!allows('assistant.tools', tool.name)) {
      violations.add(
        'tools[${tool.name}] requires assistant.tools for ${tool.name}',
      );
    }
  }

  for (final service in contributions.services) {
    if (!allows('service.provide', service.id)) {
      violations.add(
        'services[${service.id}] requires service.provide for ${service.id}',
      );
    }
  }

  for (final rule in contributions.rules) {
    final packId = rule.id ?? _rulePackId(rule.path);
    if (!allows('suggestion.rules', packId)) {
      violations.add(
        'rules[${packId ?? '?'}] requires suggestion.rules'
        '${packId == null ? '' : ' for $packId'}',
      );
    }
  }

  return violations;
}

String? _skillSlug(String path) {
  if (path.isEmpty) return null;
  final parts = path.split('/').where((part) => part.isNotEmpty).toList();
  if (parts.length >= 2 && parts.first == 'skills') return parts[1];
  return parts.isEmpty ? null : parts.first;
}

String? _rulePackId(String? path) {
  if (path == null || path.isEmpty) return null;
  final segment = path.split('/').last;
  return segment.endsWith('.json')
      ? segment.substring(0, segment.length - '.json'.length)
      : segment;
}

/// Returns permission violations for executing an external plugin runtime.
///
/// Executable plugins must explicitly declare `plugin.execute` for the runtime
/// they ship (for example `javascript`); an empty resource list is treated as
/// a wildcard only for trusted builtin manifests, external packages must name
/// their runtime explicitly.
List<String> pluginExecutablePermissionViolations({
  required ExecutablePluginRuntime runtime,
  required List<PluginPermission> permissions,
}) {
  final allowed = permissions.any(
    (permission) =>
        permission.scope == 'plugin.execute' &&
        permission.resources.contains(runtime.name),
  );
  if (allowed) return const <String>[];
  return <String>[
    'executable runtime ${runtime.name} requires plugin.execute for '
        '${runtime.name}',
  ];
}
