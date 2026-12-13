import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/domain/services/skill_package.dart';

void main() {
  test('parses SKILL.md frontmatter and body', () {
    const md = '''
---
name: pdf-processing
description: Extract text from PDFs. Use when handling PDF files.
allowed-tools: Read Bash
---

# PDF processing

Run the extract script when needed.
''';
    final result = parseSkillPackage(skillMd: md);
    expect(result.draft.slug, 'pdf-processing');
    expect(result.draft.name, 'Pdf Processing');
    expect(result.draft.description, contains('Extract text'));
    expect(result.draft.body, contains('# PDF processing'));
    expect(result.draft.allowedTools, ['Read', 'Bash']);
    expect(result.hadScripts, isFalse);
    expect(result.referenceCount, 0);
  });

  test('appends references into body', () {
    const md = '''
---
name: office
description: Office docs. Use for Word.
---

Main instructions.
''';
    final result = parseSkillPackage(
      skillMd: md,
      references: {
        'FORMAT.md': 'Use Heading 1 for titles.',
        'API.md': 'Call export first.',
      },
      hadScripts: true,
    );
    expect(result.hadScripts, isTrue);
    expect(result.referenceCount, 2);
    expect(result.draft.body, contains('## Reference: API.md'));
    expect(result.draft.body, contains('Call export first.'));
    expect(result.draft.body, contains('## Reference: FORMAT.md'));
  });

  test('rejects missing frontmatter', () {
    expect(
      () => parseSkillPackage(skillMd: '# No frontmatter\n'),
      throwsA(isA<FormatException>()),
    );
  });
}
