import 'dart:io';

import 'package:luminous/features/settings/domain/services/skill_package.dart';
import 'package:path/path.dart' as p;

/// Load an on-disk Agent Skills folder into a [SkillPackageParseResult].
///
/// Throws [FormatException] when the path is not a recognizable skill package.
Future<SkillPackageParseResult> loadSkillPackageDirectory(
  String directoryPath,
) async {
  final dir = Directory(directoryPath);
  if (!await dir.exists()) {
    throw const FormatException('Skill directory not found');
  }
  final skillFile = File(p.join(directoryPath, 'SKILL.md'));
  if (!await skillFile.exists()) {
    throw const FormatException('SKILL.md missing');
  }
  final skillMd = await skillFile.readAsString();
  final references = <String, String>{};
  final referencesDir = Directory(p.join(directoryPath, 'references'));
  if (await referencesDir.exists()) {
    await for (final entity in referencesDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!name.toLowerCase().endsWith('.md')) continue;
      references[name] = await entity.readAsString();
    }
  }
  final scriptsDir = Directory(p.join(directoryPath, 'scripts'));
  final hadScripts = await scriptsDir.exists();
  return parseSkillPackage(
    skillMd: skillMd,
    references: references,
    hadScripts: hadScripts,
  );
}
