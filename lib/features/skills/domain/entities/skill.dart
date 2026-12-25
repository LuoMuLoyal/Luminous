import 'package:flutter/foundation.dart';

/// Installed assistant skill (prompt + optional tool allow-list).
@immutable
class SkillSummary {
  const SkillSummary({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.body,
    required this.allowedTools,
    required this.enabled,
  });

  final String id;
  final String slug;
  final String name;
  final String description;
  final String body;
  final List<String> allowedTools;
  final bool enabled;
}

/// Fields required to install a new skill.
@immutable
class SkillDraft {
  const SkillDraft({
    required this.slug,
    required this.name,
    required this.description,
    required this.body,
    this.allowedTools = const <String>[],
  });

  final String slug;
  final String name;
  final String description;
  final String body;
  final List<String> allowedTools;
}
