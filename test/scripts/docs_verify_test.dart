import 'package:flutter_test/flutter_test.dart';

import '../../scripts/docs/coverage.dart';

void main() {
  group('parseFrontMatter', () {
    test('flattens one level of nesting to parent.child', () {
      final frontMatter = parseFrontMatter('''
---
type: how-to
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-01T00:00:00Z"
---

# Doc
''');

      expect(frontMatter['type'], 'how-to');
      expect(frontMatter['generated'], isEmpty);
      expect(frontMatter['generated.by'], '"team:frontend"');
      expect(frontMatter['generated.at'], '"2026-12-01T00:00:00Z"');
    });
  });

  group('analyzeDocFreshness', () {
    test('flags concepts whose generated.at is older than the threshold', () {
      final report = analyzeDocFreshness(
        contentByPath: {'docs/TODO.md': _concept(at: '2026-01-01')},
        today: '2026-08-02',
      );

      expect(report.staleConcepts, ['docs/TODO.md']);
      expect(report.deprecatedNotArchived, isEmpty);
      expect(report.hasWarnings, isTrue);
    });

    test('keeps recently generated concepts fresh', () {
      final report = analyzeDocFreshness(
        contentByPath: {'docs/TODO.md': _concept(at: '2026-08-02')},
        today: '2026-08-02',
      );

      expect(report.staleConcepts, isEmpty);
      expect(report.hasWarnings, isFalse);
    });

    test('reports concepts marked status: deprecated for archiving', () {
      final report = analyzeDocFreshness(
        contentByPath: {
          'docs/reference/Removed.md': _concept(
            at: '2026-07-01',
            status: 'deprecated',
          ),
        },
        today: '2026-08-02',
      );

      expect(report.deprecatedNotArchived, ['docs/reference/Removed.md']);
      expect(report.staleConcepts, isEmpty);
      expect(report.hasWarnings, isTrue);
    });

    test('honours an explicit stale_after over the generated.at age', () {
      final report = analyzeDocFreshness(
        contentByPath: {
          'docs/reference/Policy.md': _concept(
            at: '2020-01-01',
            extra: 'stale_after: "2026-12-31T00:00:00Z"',
          ),
        },
        today: '2026-08-02',
      );

      expect(report.staleConcepts, isEmpty);
    });

    test('flags a concept whose stale_after has passed', () {
      final report = analyzeDocFreshness(
        contentByPath: {
          'docs/reference/Policy.md': _concept(
            at: '2026-07-01',
            extra: 'stale_after: "2026-08-01T00:00:00Z"',
          ),
        },
        today: '2026-08-02',
      );

      expect(report.staleConcepts, ['docs/reference/Policy.md']);
    });

    test('does not age-check a draft', () {
      final report = analyzeDocFreshness(
        contentByPath: {
          'docs/reference/adr/0009-x.md': _concept(
            at: '2025-01-01',
            status: 'draft',
          ),
        },
        today: '2026-08-02',
      );

      expect(report.hasWarnings, isFalse);
    });

    test('ignores docs without front-matter', () {
      final report = analyzeDocFreshness(
        contentByPath: {
          'docs/logs/migration-log/2026-08-02.md': '# 2026-08-02 迁移日志\n',
        },
        today: '2026-08-02',
      );

      expect(report.hasWarnings, isFalse);
    });
  });

  group('findDocsMissingFrontMatter', () {
    test('flags required docs without complete OKF front-matter', () {
      final missing = findDocsMissingFrontMatter(
        ['docs/TODO.md', 'docs/reference/routing.md'],
        {
          'docs/TODO.md': _concept(at: '2026-08-02'),
          'docs/reference/routing.md': '# Routing\n',
        },
      );

      expect(missing, ['docs/reference/routing.md']);
    });

    test('flags a concept that carries status but no type', () {
      final missing = findDocsMissingFrontMatter(
        ['docs/howto/x.md'],
        {
          'docs/howto/x.md': '''
---
status: stable
generated:
  by: "team:frontend"
  at: "2026-08-02T00:00:00Z"
---

# X
''',
        },
      );

      expect(missing, ['docs/howto/x.md']);
    });

    test('exempts ADRs from the front-matter requirement', () {
      final missing = findDocsMissingFrontMatter(
        ['docs/reference/adr/0001-x.md'],
        {'docs/reference/adr/0001-x.md': '# ADR\n'},
      );

      expect(missing, isEmpty);
    });
  });

  group('isActiveDoc / isFrontMatterRequired', () {
    test('classifies the de-numbered layout', () {
      expect(isActiveDoc('docs/README.md'), isTrue);
      expect(isActiveDoc('docs/TODO.md'), isTrue);
      expect(isActiveDoc('docs/reference/routing.md'), isTrue);
      expect(isActiveDoc('docs/howto/add-localization.md'), isTrue);
      expect(isActiveDoc('docs/reference/adr/0001-x.md'), isTrue);
      expect(isActiveDoc('docs/logs/migration-log/2026-09-15.md'), isFalse);
      expect(isActiveDoc('docs/archive/old-note.md'), isFalse);

      expect(isFrontMatterRequired('docs/reference/routing.md'), isTrue);
      expect(isFrontMatterRequired('docs/reference/adr/0001-x.md'), isFalse);
      expect(isFrontMatterRequired('docs/README.md'), isFalse);
    });
  });

  group('readershipSubjectPaths', () {
    final contentByPath = <String, String>{
      'docs/TODO.md': _concept(at: '2026-08-02'),
      'docs/product/Product_Vision.md': _concept(at: '2026-08-02'),
      'docs/howto/add-localization.md': _concept(at: '2026-08-02'),
      'docs/reference/Forui_Reference.md': _concept(
        at: '2026-08-02',
        status: 'deprecated',
      ),
      'docs/reference/adr/0001-x.md': '# ADR\n',
    };

    test('includes current reference/product concepts', () {
      final subjects = readershipSubjectPaths([
        'docs/TODO.md',
        'docs/product/Product_Vision.md',
      ], contentByPath);

      expect(
        subjects,
        containsAll(['docs/TODO.md', 'docs/product/Product_Vision.md']),
      );
    });

    test('excludes deprecated, how-to, ADR and README docs', () {
      final subjects = readershipSubjectPaths([
        'docs/reference/Forui_Reference.md',
        'docs/howto/add-localization.md',
        'docs/reference/adr/0001-x.md',
        'docs/howto/README.md',
      ], contentByPath);

      expect(subjects, isEmpty);
    });
  });
}

/// A minimal OKF concept. [status] defaults to `stable`, [at] is the
/// `generated.at` instant.
String _concept({required String at, String status = 'stable', String? extra}) {
  final lines = <String>[
    '---',
    'type: reference',
    'status: $status',
    'generated:',
    '  by: "team:frontend"',
    '  at: "${at}T00:00:00Z"',
    ?extra,
    '---',
    '',
    '# Doc',
    '',
  ];
  return lines.join('\n');
}
