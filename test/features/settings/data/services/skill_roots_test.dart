import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/data/services/skill_roots.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempHome;

  setUp(() async {
    tempHome = await Directory.systemTemp.createTemp('luminous-skill-roots-');
  });

  tearDown(() async {
    if (await tempHome.exists()) {
      await tempHome.delete(recursive: true);
    }
  });

  test('userSkillRoots lists harness-standard paths under home', () {
    final roots = userSkillRoots(home: tempHome.path);
    expect(
      roots.map((r) => r.label),
      containsAll(<String>['.agents/skills', '.dsh/skills', '.claude/skills']),
    );
    expect(
      roots.firstWhere((r) => r.label == '.agents/skills').path,
      p.join(tempHome.path, '.agents', 'skills'),
    );
  });

  test(
    'discoverLocalSkills finds directory bundles and flat markdown',
    () async {
      final agents = Directory(p.join(tempHome.path, '.agents', 'skills'));
      await agents.create(recursive: true);
      final bundle = Directory(p.join(agents.path, 'pdf-processing'));
      await bundle.create();
      await File(p.join(bundle.path, 'SKILL.md')).writeAsString('''
---
name: pdf-processing
description: Extract PDFs.
---

Body.
''');
      await File(
        p.join(agents.path, 'quick-note.md'),
      ).writeAsString('# Quick note\n');

      final found = await discoverLocalSkills(home: tempHome.path);
      expect(
        found.map((c) => c.name),
        containsAll(<String>['pdf-processing', 'quick-note']),
      );
      final loaded = await loadLocalSkillCandidate(
        found.firstWhere((c) => c.name == 'pdf-processing'),
      );
      expect(loaded.draft.slug, 'pdf-processing');
      expect(loaded.draft.body, contains('Body.'));
    },
  );
}
