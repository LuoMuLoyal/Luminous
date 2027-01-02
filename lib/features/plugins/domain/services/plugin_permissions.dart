import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Returns human-readable permission violations for a plugin manifest's
/// `contributes` block against its declared [permissions].
///
/// Contributions are only allowed when the manifest declares the matching
/// scope (and resource, when the contribution has a stable identifier). An
/// empty list means every contribution is covered.
List<String> pluginContributionPermissionViolations({
  required Map<String, dynamic> contributes,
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

  final components = contributes['components'];
  if (components is List && components.isNotEmpty) {
    final hasReadScope = permissions.any(
      (permission) => permission.scope.endsWith('.read'),
    );
    if (!hasReadScope) {
      violations.add('components require a declared *.read permission');
    }
  }

  final layoutTemplates = contributes['layoutTemplates'];
  if (layoutTemplates is List) {
    for (final raw in layoutTemplates) {
      if (raw is! Map) continue;
      final surface = raw['surface'] as String?;
      if (!allows('layout.write', surface)) {
        violations.add(
          'layoutTemplates[${raw['id'] ?? '?'}] requires layout.write'
          '${surface == null ? '' : ' for $surface'}',
        );
      }
    }
  }

  final skills = contributes['skills'];
  if (skills is List) {
    for (final raw in skills) {
      if (raw is! Map) continue;
      final path = raw['path'] as String?;
      final slug = _skillSlug(path);
      if (!allows('assistant.skills', slug)) {
        violations.add('skills[$path] requires assistant.skills for $slug');
      }
    }
  }

  final connectors = contributes['connectors'];
  if (connectors is List) {
    for (final raw in connectors) {
      if (raw is! Map) continue;
      final slug = raw['slug'] as String?;
      if (!allows('assistant.connectors', slug)) {
        violations.add(
          'connectors[$slug] requires assistant.connectors for $slug',
        );
      }
    }
  }

  final tools = contributes['tools'];
  if (tools is List) {
    for (final raw in tools) {
      if (raw is! Map) continue;
      final name = raw['name'] as String?;
      if (!allows('assistant.tools', name)) {
        violations.add('tools[$name] requires assistant.tools for $name');
      }
    }
  }

  final rules = contributes['rules'];
  if (rules is List) {
    for (final raw in rules) {
      if (raw is! Map) continue;
      final path = raw['path'] as String?;
      final packId = raw['id'] as String? ?? _rulePackId(path);
      if (!allows('suggestion.rules', packId)) {
        violations.add(
          'rules[${packId ?? '?'}] requires suggestion.rules'
          '${packId == null ? '' : ' for $packId'}',
        );
      }
    }
  }

  return violations;
}

String? _skillSlug(String? path) {
  if (path == null || path.isEmpty) return null;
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
