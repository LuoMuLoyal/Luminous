import 'dart:io';

import 'package:luminous/features/settings/data/services/skill_package_loader.dart';
import 'package:luminous/features/settings/domain/services/skill_package.dart';
import 'package:path/path.dart' as p;

/// One discoverable skill under a harness-standard user root
/// (DSH `user-agents` / `user-dsh`, Claude `.claude/skills`, …).
class LocalSkillCandidate {
  const LocalSkillCandidate({
    required this.rootLabel,
    required this.directoryPath,
    required this.name,
  });

  /// Short root tag for the list row (e.g. `.agents/skills`).
  final String rootLabel;

  /// Absolute path to the skill directory (or parent of a flat `.md`).
  final String directoryPath;

  /// Directory / file stem name (kebab-case expected by Agent Skills).
  final String name;
}

/// User-level skill roots scanned like DSH `dsh-skill-filesystem`
/// (`~/.agents/skills`, `~/.dsh/skills`) plus Claude/Cursor compat dirs.
List<({String label, String path})> userSkillRoots({String? home}) {
  final resolvedHome =
      home ??
      Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'];
  if (resolvedHome == null || resolvedHome.isEmpty) {
    return const <({String label, String path})>[];
  }
  return <({String label, String path})>[
    (label: '.agents/skills', path: p.join(resolvedHome, '.agents', 'skills')),
    (label: '.dsh/skills', path: p.join(resolvedHome, '.dsh', 'skills')),
    (label: '.claude/skills', path: p.join(resolvedHome, '.claude', 'skills')),
    (label: '.cursor/skills', path: p.join(resolvedHome, '.cursor', 'skills')),
    (label: '.codex/skills', path: p.join(resolvedHome, '.codex', 'skills')),
  ];
}

/// Scan harness skill roots for directory bundles (`name/SKILL.md`) and
/// flat files (`name.md`), matching DSH local discovery (no nested recursion).
Future<List<LocalSkillCandidate>> discoverLocalSkills({String? home}) async {
  final out = <LocalSkillCandidate>[];
  final seen = <String>{};
  for (final root in userSkillRoots(home: home)) {
    final dir = Directory(root.path);
    if (!await dir.exists()) continue;
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is Directory) {
        final skillMd = File(p.join(entity.path, 'SKILL.md'));
        if (!await skillMd.exists()) continue;
        final name = p.basename(entity.path);
        if (!seen.add(name)) continue;
        out.add(
          LocalSkillCandidate(
            rootLabel: root.label,
            directoryPath: entity.path,
            name: name,
          ),
        );
      } else if (entity is File) {
        final base = p.basename(entity.path);
        if (!base.toLowerCase().endsWith('.md')) continue;
        if (base.toLowerCase() == 'skill.md') continue;
        final name = p.basenameWithoutExtension(entity.path);
        if (!seen.add(name)) continue;
        // Flat markdown: treat the file's parent as a one-file package via
        // a temporary parse of the file content at install time.
        out.add(
          LocalSkillCandidate(
            rootLabel: root.label,
            directoryPath: entity.path,
            name: name,
          ),
        );
      }
    }
  }
  out.sort((a, b) => a.name.compareTo(b.name));
  return out;
}

/// Load a [LocalSkillCandidate] into a [SkillPackageParseResult].
///
/// Directory paths use [loadSkillPackageDirectory]. Flat `.md` paths are
/// parsed as a single SKILL.md body (DSH flat-file shape).
Future<SkillPackageParseResult> loadLocalSkillCandidate(
  LocalSkillCandidate candidate,
) async {
  final path = candidate.directoryPath;
  final type = await FileSystemEntity.type(path, followLinks: false);
  if (type == FileSystemEntityType.directory) {
    return loadSkillPackageDirectory(path);
  }
  if (type == FileSystemEntityType.file) {
    final content = await File(path).readAsString();
    // Flat files may omit YAML; wrap as minimal Agent Skills frontmatter.
    final skillMd = content.trimLeft().startsWith('---')
        ? content
        : '''
---
name: ${candidate.name}
description: ${candidate.name}
---

$content
''';
    return parseSkillPackage(skillMd: skillMd);
  }
  throw const FormatException('Skill path not found');
}
