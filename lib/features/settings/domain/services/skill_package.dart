import 'package:luminous/features/settings/domain/entities/skill.dart';
import 'package:yaml/yaml.dart';

/// Result of reading an Agent Skills directory (`SKILL.md` + optional refs).
class SkillPackageParseResult {
  const SkillPackageParseResult({
    required this.draft,
    required this.hadScripts,
    required this.referenceCount,
  });

  final SkillDraft draft;

  /// `scripts/` existed; Lucent body-only skills cannot run them.
  final bool hadScripts;

  /// How many `references/*` files were appended into [SkillDraft.body].
  final int referenceCount;
}

/// Parse Agent Skills package text into a [SkillDraft] for Lucent install.
///
/// Spec: https://agentskills.io/specification — directory with `SKILL.md`
/// (YAML frontmatter + markdown), optional `scripts/`, `references/`, `assets/`.
///
/// Lucent skills are a single `body` string. This packs the markdown body and
/// any `references/` markdown into that field. Scripts are detected but not
/// executed or uploaded as binaries.
SkillPackageParseResult parseSkillPackage({
  required String skillMd,
  Map<String, String> references = const <String, String>{},
  bool hadScripts = false,
}) {
  final trimmed = skillMd.trimLeft();
  if (!trimmed.startsWith('---')) {
    throw const FormatException('SKILL.md must start with YAML frontmatter');
  }
  final end = trimmed.indexOf('\n---', 3);
  if (end < 0) {
    throw const FormatException('SKILL.md frontmatter is not closed');
  }
  final frontmatter = trimmed.substring(3, end).trim();
  var body = trimmed.substring(end + 4).trimLeft();
  if (body.startsWith('\n')) {
    body = body.substring(1);
  }

  final yaml = loadYaml(frontmatter);
  if (yaml is! YamlMap) {
    throw const FormatException('SKILL.md frontmatter must be a mapping');
  }
  final nameRaw = yaml['name'];
  final descriptionRaw = yaml['description'];
  if (nameRaw is! String || nameRaw.trim().isEmpty) {
    throw const FormatException('SKILL.md frontmatter requires name');
  }
  if (descriptionRaw is! String || descriptionRaw.trim().isEmpty) {
    throw const FormatException('SKILL.md frontmatter requires description');
  }

  final slug = nameRaw.trim();
  final displayName = _humanizeSlug(slug);
  final description = descriptionRaw.trim();

  final buffer = StringBuffer(body.trimRight());
  var referenceCount = 0;
  final sortedKeys = references.keys.toList()..sort();
  for (final key in sortedKeys) {
    final content = references[key]?.trim();
    if (content == null || content.isEmpty) continue;
    referenceCount += 1;
    buffer
      ..writeln()
      ..writeln()
      ..writeln('## Reference: $key')
      ..writeln()
      ..write(content.trimRight());
  }

  final allowedTools = _parseAllowedTools(yaml['allowed-tools']);

  return SkillPackageParseResult(
    draft: SkillDraft(
      slug: slug,
      name: displayName,
      description: description,
      body: buffer.toString().trim(),
      allowedTools: allowedTools,
    ),
    hadScripts: hadScripts,
    referenceCount: referenceCount,
  );
}

List<String> _parseAllowedTools(Object? raw) {
  if (raw == null) return const <String>[];
  if (raw is String) {
    return raw
        .split(RegExp(r'\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
  if (raw is YamlList) {
    return raw
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

String _humanizeSlug(String slug) {
  return slug
      .split('-')
      .where((part) => part.isNotEmpty)
      .map(
        (part) =>
            '${part[0].toUpperCase()}${part.length > 1 ? part.substring(1) : ''}',
      )
      .join(' ');
}
